#!/usr/bin/env python3
"""Claude-side prep (OPSYONAL — hindi kailangang takbuhin ni AC): Natural Earth 1:10m → compact raw para sa H6d-3.

Kailangan: pip install shapely  + ang NE geojson files (github.com/nvkelso/natural-earth-vector/geojson):
  ne_10m_admin_0_countries, ne_10m_populated_places_simple, ne_10m_geography_regions_polys,
  ne_10m_geography_regions_elevation_points, ne_10m_lakes, ne_10m_rivers_lake_centerlines, ne_10m_geography_marine_polys
Usage: python tool/knowledge/prep_natural_earth.py NE_DIR OUT_JSON STATES_JSON   (STATES_JSON = listahan ng 195 ISO3)
Pagkatapos, tinanggal ang hindi ginagamit ng gen_world_places.py (trim sa dulo) → raw/world_places_2026-12-21.json.

Binabasa ang NE geojson (github.com/nvkelso/natural-earth-vector, public domain) at sinusulat ang
assets_src/knowledge/raw/world_places_2026-12-21.json: mga lungsod, bundok, kabundukan, pulo, lawa,
ilog, disyerto, dagat/look/kipot — bawat isa may listahan ng bansang sakop (ISO3), kinuwenta gamit
ang shapely. Usage: python prep_places.py NE_DIR OUT_JSON
"""
import json, math, sys
from collections import defaultdict
from shapely.geometry import shape, Point
from shapely.ops import unary_union
from shapely.strtree import STRtree

NE, OUT = sys.argv[1], sys.argv[2]
STATES = set(json.load(open(sys.argv[3])))   # 195 ISO3


def feats(n):
    out = []
    for f in json.load(open(f'{NE}/{n}.geojson'))['features']:
        p = {k.lower(): v for k, v in f['properties'].items()}
        out.append((p, f['geometry']))
    return out


# ── bansa (pati teritoryo → may-ari) ──
FIX = {'PSX': 'PSE', 'SDS': 'SSD', 'KAB': 'KAZ', 'SOL': 'SOM', 'CYN': 'CYP', 'USG': 'CUB'}
cs = feats('ne_10m_admin_0_countries')
sov = {}
for p, g in cs:
    a = FIX.get(p['adm0_a3'], p['adm0_a3'])
    if a in STATES:
        sov.setdefault(p['sov_a3'], a)
geoms, owner, terr = [], [], []
for p, g in cs:
    a = FIX.get(p['adm0_a3'], p['adm0_a3'])
    if a in STATES:
        o, t = a, None
    elif p['sov_a3'] in sov:
        o, t = sov[p['sov_a3']], p['admin']
    else:
        o, t = None, p['admin']      # Kosovo, W. Sahara, Antarctica, atbp.
    geoms.append(shape(g).buffer(0))
    owner.append(o); terr.append(t)
tree = STRtree(geoms)


def km2(geom):
    lat = geom.centroid.y
    return geom.area * (111.32 ** 2) * math.cos(math.radians(lat))


def countries_of(geom, share=0.02, buf=0.0):
    g = geom.buffer(buf) if buf else geom
    hits = []
    tot = g.area if g.area > 0 else g.length
    for i in tree.query(g):
        inter = geoms[i].intersection(g)
        v = inter.area if g.area > 0 else inter.length
        if tot and v / tot >= share and (owner[i] or terr[i]):
            hits.append((v, owner[i], terr[i]))
    hits.sort(reverse=True)
    isos, terrs = [], []
    for v, o, t in hits:
        if o and o not in isos:
            isos.append(o)
        if t and o and t not in terrs:
            terrs.append([o, t])
        if not o and t:
            terrs.append([None, t])
    return isos, terrs


def country_at(lon, lat):
    pt = Point(lon, lat)
    for i in tree.query(pt):
        if geoms[i].contains(pt):
            return owner[i], terr[i]
    best = min(((geoms[i].distance(pt), i) for i in tree.query(pt.buffer(0.3))), default=None)
    if best:
        return owner[best[1]], terr[best[1]]
    return None, None


out = {'note': 'Natural Earth 1:10m (public domain), github.com/nvkelso/natural-earth-vector, pulled 2026-12-21. '
               'Countries per feature computed with shapely (area/length share ≥ 2%). Not shipped in the app.'}

# ── lungsod ──
cities = []
for p, g in feats('ne_10m_populated_places_simple'):
    a = FIX.get(p['adm0_a3'], p['adm0_a3'])
    if a not in STATES or p['featurecla'] in ('Scientific station', 'Meteorological Station', 'Historic place'):
        continue
    cities.append([p['name'], p['nameascii'], p['namealt'] or '', a, p['adm1name'] or '',
                   1 if p['featurecla'].startswith('Admin-0 capital') else 0, p['pop_max'],
                   round(p['latitude'], 2), round(p['longitude'], 2)])
out['cities_cols'] = ['name', 'ascii', 'alt', 'iso', 'adm1', 'cap', 'pop_ne', 'lat', 'lon']
out['cities'] = cities

# ── bundok (elevation points) ──
mts = []
for p, g in feats('ne_10m_geography_regions_elevation_points'):
    if p['featurecla'] not in ('mountain', 'depression', 'plateau', 'pass'):
        continue
    lon, lat = g['coordinates'][:2]
    o, t = country_at(lon, lat)
    near = set()
    pt = Point(lon, lat)
    for i in tree.query(pt.buffer(0.03)):
        if geoms[i].distance(pt) < 0.03 and owner[i]:
            near.add(owner[i])
    isos = [o] + sorted(near - {o}) if o else sorted(near)
    mts.append({'name': p['name'], 'cla': p['featurecla'], 'elev': p['elevation'], 'isos': isos,
                'terr': t if (t and o and t != o) else None, 'sr': p['scalerank'], 'qid': p['wikidataid'],
                'region': p['region'], 'lat': round(lat, 3), 'lon': round(lon, 3)})
out['peaks'] = mts

# ── polygons: kabundukan, pulo, disyerto, atbp. ──
polys = []
for p, g in feats('ne_10m_geography_regions_polys'):
    if p['featurecla'] in ('Continent', 'Dragons-be-here', 'Geoarea'):
        continue
    geom = shape(g).buffer(0)
    isos, terrs = countries_of(geom, share=0.02, buf=0.02 if 'Island' in p['featurecla'] else 0)
    polys.append({'name': p['name'], 'cla': p['featurecla'], 'isos': isos, 'terrs': terrs,
                  'km2': round(km2(geom)), 'sr': p['scalerank'], 'qid': p['wikidataid'], 'region': p['region'],
                  'subregion': p['subregion']})
out['regions'] = polys

# ── lawa ──
lk = defaultdict(list)
meta = {}
for p, g in feats('ne_10m_lakes'):
    if not p['name']:
        continue
    lk[p['name']].append(shape(g).buffer(0))
    m = meta.setdefault(p['name'], {'sr': p['scalerank'], 'dam': p['dam_name'], 'year': p['year'], 'qid': p['wikidataid'],
                                    'cla': p['featurecla']})
    m['sr'] = min(m['sr'], p['scalerank'])
lakes = []
for n, gs in lk.items():
    geom = unary_union(gs)
    isos, terrs = countries_of(geom, share=0.01, buf=0.05)
    lakes.append({'name': n, 'km2': round(km2(geom)), 'isos': isos, 'terrs': terrs, **meta[n]})
out['lakes'] = lakes

# ── ilog ──
rv = defaultdict(list)
rmeta = {}
for p, g in feats('ne_10m_rivers_lake_centerlines'):
    if not p['name'] or p['featurecla'] not in ('River', 'Lake Centerline'):
        continue
    rv[p['name']].append(shape(g))
    m = rmeta.setdefault(p['name'], {'sr': p['scalerank'], 'qid': p.get('wikidataid')})
    m['sr'] = min(m['sr'], p['scalerank'])
rivers = []
for n, gs in rv.items():
    geom = unary_union(gs)
    isos, terrs = countries_of(geom, share=0.02)
    # simula → dulo: bansa ng pinakamahabang segment na dulo — hindi ginagamit; listahan lang
    rivers.append({'name': n, 'isos': isos, 'terrs': terrs, 'sr': rmeta[n]['sr'], 'qid': rmeta[n]['qid'],
                   'km_line': round(geom.length * 111.32 * math.cos(math.radians(geom.centroid.y)))})
out['rivers'] = rivers

# ── dagat, look, kipot ──
mar = []
for p, g in feats('ne_10m_geography_marine_polys'):
    if not p['name'] or p['featurecla'] in ('generic', 'river', 'reef'):
        continue
    geom = shape(g).buffer(0)
    hits = []
    for i in tree.query(geom.buffer(0.15)):
        if owner[i] and geoms[i].distance(geom) < 0.15:
            inter = geoms[i].intersection(geom.buffer(0.15))
            hits.append((inter.length + inter.area, owner[i]))
    hits.sort(reverse=True)
    isos = []
    for v, o in hits:
        if o not in isos:
            isos.append(o)
    mar.append({'name': p['name'], 'cla': p['featurecla'], 'isos': isos, 'sr': p['scalerank'],
                'qid': p.get('wikidataid'), 'km2': round(km2(geom))})
out['marine'] = mar

# ── bansa: hilaga/timog, silangan/kanluran, landlocked ──
ocean = unary_union([shape(g).buffer(0) for p, g in feats('ne_10m_geography_marine_polys')
                     if p['featurecla'] in ('ocean', 'sea', 'gulf', 'bay', 'strait', 'channel', 'sound')])
cinfo = {}
for i, gm in enumerate(geoms):
    o = owner[i]
    if o and terr[i] is None:
        if o in cinfo:
            continue
        b = gm.bounds
        cinfo[o] = {'minx': round(b[0], 2), 'miny': round(b[1], 2), 'maxx': round(b[2], 2), 'maxy': round(b[3], 2),
                    'cx': round(gm.representative_point().x, 2), 'cy': round(gm.representative_point().y, 2)}
out['country_box'] = cinfo
json.dump(out, open(OUT, 'w'), ensure_ascii=False, separators=(',', ':'))
print({k: len(v) for k, v in out.items() if isinstance(v, (list, dict))})


# ── trim: itira lang ang ginagamit ng gen_world_places.py (pareho ang output) ──
out['peaks'] = [p for p in out['peaks'] if p['cla'] == 'mountain' and p['isos']]
out['regions'] = [r for r in out['regions'] if r['isos'] and r['sr'] <= 5]
out['lakes'] = [l for l in out['lakes'] if l['isos'] and (l['sr'] <= 3 or l['km2'] >= 2500)]
out.pop('rivers', None)   # hand-written ang ilog (world_places_data.RIVERS)
out['marine'] = [m for m in out['marine'] if m['sr'] <= 6]
out['note'] += ' Trimmed to what gen_world_places.py uses (rivers are hand-written, so not kept).'
json.dump(out, open(OUT, 'w'), ensure_ascii=False, separators=(',', ':'))
print('trimmed (cities: filter by hand-listed names done separately in Dec 2026 run)')