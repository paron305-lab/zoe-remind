"""H6+2 — Tech & IT: AI at machine learning (te6). Binabasa ng gen_tech.py. Anyo: tingnan ang tech1."""

TERMS = """
@ te6 define dive_into_deep_learning
machine learning|=|Machine learning is a part of AI where a program finds patterns in examples instead of following rules written by hand. A spam filter learns from marked emails.|Ang machine learning ay bahagi ng AI kung saan natututo ang programa sa mga halimbawa sa halip na tuntuning isinulat. Natututo ang spam filter sa mga email na may marka.|ML
~AI, machine learning and deep learning|AI, machine learning at deep learning|AI is the wide goal of smart behavior. Machine learning is a way to reach it by learning from data. Deep learning is machine learning with many-layered neural networks.|AI ang malawak na layunin. Machine learning ang paraan na natututo sa datos. Machine learning na may maraming patong na neural network ang deep learning.|difference
~supervised and unsupervised learning|supervised at unsupervised learning|Supervised learning trains on examples with answers, like photos labeled cat. Unsupervised learning looks for groups in data that has no labels.|May sagot ang halimbawa sa supervised learning, gaya ng larawang may tatak na pusa. Naghahanap ng grupo sa datos na walang label ang unsupervised.|labeled data
reinforcement learning|=|In reinforcement learning a program tries actions and learns from rewards and penalties, like a pet learning tricks. It is used in games and robots.|Sa reinforcement learning, sumusubok ang programa at natututo sa gantimpala at parusa, parang alagang tinuturuan. Gamit sa laro at robot.|reward;agent
a neural network|neural network|A neural network is layers of simple math units with adjustable weights. Training changes the weights until the output fits the examples. It is only loosely inspired by the brain.|Ang neural network ay mga patong ng simpleng math unit na may naaayos na weight. Binabago ito ng training hanggang tumugma sa halimbawa. Malayong hango lang ito sa utak.|weights;layers
q How does a neural network work? || Ano ang neural network sa AI?
deep learning|=|Deep learning uses neural networks with many layers. It powers speech recognition, photo search, translation and chatbots, and needs much data and computing.|Gumagamit ang deep learning ng neural network na maraming patong. Nasa likod ito ng speech recognition, photo search, pagsasalin at chatbot, at kailangan ng maraming datos at kuwenta.
a large language model|large language model|A large language model is trained on huge amounts of text to predict the next piece of text. That lets it answer, summarize and write, but it can state false things confidently.|Sinanay ang large language model sa napakaraming teksto para hulaan ang susunod. Kaya nitong sumagot, magbuod at magsulat, pero puwedeng magsabi ng mali nang may kumpiyansa.|LLM;ChatGPT;Qwen
q What is an LLM? || Ano ang LLM?
generative AI|=|Generative AI makes new text, images, sound, video or code from patterns it learned. Check its facts and follow school or work rules on using it.|Gumagawa ang generative AI ng bagong teksto, larawan, tunog, video o code mula sa natutunang pattern. Suriin ang sagot at sundin ang tuntunin ng paaralan o trabaho.|gen AI
an AI hallucination|AI hallucination|A hallucination is when an AI gives false or made-up information that sounds right, like a fake book title. Verify names, numbers and sources yourself.|Hallucination ang tawag kapag nagbigay ang AI ng gawa-gawa na mukhang tama, gaya ng pekeng pamagat ng libro. Suriin ang pangalan, numero at source.|made-up answers
q Why does AI make up answers? || Bakit nag-iimbento ng sagot ang AI?
a prompt|prompt sa AI|A prompt is the instruction you give an AI. Good ones say the task, the background, the format and an example.|Ang prompt ay utos na ibinibigay sa AI. Maganda kung may gawain, konteksto, format at halimbawa.|instruction
prompt engineering|=|Prompt engineering is writing and testing instructions so an AI gives better answers: be specific, give examples, set the format and ask it to say when it does not know.|Ang prompt engineering ay pagsulat at pagsubok ng utos para humusay ang sagot ng AI: maging tiyak, magbigay ng halimbawa, itakda ang format at ipasabi kung hindi alam.
a token in AI|token sa AI|A token is a small piece of text a model reads, often a word part. In English about 4 letters make a token. Limits and prices are counted in tokens. Tagalog often needs more.|Ang token ay maliit na piraso ng teksto na binabasa ng model, madalas bahagi ng salita. Mga 4 na letra sa English. Sa token binibilang ang limit at presyo. Mas marami ang kailangan ng Tagalog.|tokenizer
a context window|context window|The context window is how much text a model can consider at once, counted in tokens. When a chat gets longer than that, the oldest parts drop out.|Ang context window ay dami ng tekstong kayang isaalang-alang ng model nang sabay, sa token. Kapag lumampas ang chat, nawawala ang pinakaluma.|memory limit
the transformer model|transformer sa AI|The transformer is the neural network design behind modern language models, presented by Google researchers in 2017. Its attention method lets it weigh how words relate.|Transformer ang disenyo ng neural network sa likod ng modernong language model, ipinakilala ng mga mananaliksik ng Google noong 2017. Attention ang paraan nito sa pagtimbang ng ugnayan ng mga salita.|Attention Is All You Need
the attention mechanism|attention mechanism|Attention lets a model decide which other words matter most when it handles one word, such as linking "it" to the right noun.|Pinapapili ng attention ang model kung aling ibang salita ang mahalaga sa isang salita, gaya ng pag-ugnay ng "it" sa tamang pangngalan.|self-attention
~training and inference|training at inference|Training is when a model learns by adjusting its weights, and it takes much time and power. Inference is using the finished model to answer.|Sa training, natututo ang model sa pagbabago ng weight at malakas sa oras at kuryente. Inference ang paggamit ng tapos na model para sumagot.
~training, validation and test data|training, validation at test data|Training data teaches the model, validation data helps choose settings, and test data is kept aside for a fair final score.|Nagtuturo ang training data, tumutulong pumili ng settings ang validation data, at itinatabi ang test data para sa patas na huling score.|data split
overfitting|=|Overfitting is when a model memorizes its training examples and does badly on new ones, like a student who memorized the answer key. More data and simpler models help.|Overfitting kapag kinabisa ng model ang halimbawa at mahina sa bago, parang estudyanteng nagkabisa ng answer key. Tulong ang mas maraming datos at mas simpleng model.
~overfitting and underfitting|overfitting at underfitting|An overfit model learned the examples too exactly; an underfit one learned too little. The aim is a model that does well on data it has not seen.|Sobrang eksakto ang natutunan ng overfit; kulang ang underfit. Layunin ang mahusay sa datos na hindi pa nakita.
~classification and regression|classification at regression|Classification predicts a group, like spam or not spam. Regression predicts a number, like a house price.|Grupo ang hula ng classification, gaya ng spam o hindi. Numero ang hula ng regression, gaya ng presyo ng bahay.
fine-tuning a model|fine-tuning ng model|Fine-tuning trains an already trained model a bit more on special examples so it fits a task or voice. It needs far less data than starting over.|Dagdag na training ang fine-tuning sa nasanay nang model gamit ang espesyal na halimbawa para bumagay sa gawain o boses. Mas kaunting datos kaysa magsimula sa umpisa.|fine tune
LoRA|LoRA sa AI|LoRA, low-rank adaptation, fine-tunes a model by training small add-on matrices and leaving the big model unchanged. The adapter file can be just a few megabytes.|Sa LoRA o low-rank adaptation, maliliit na dagdag na matrix ang sinasanay at hindi ginagalaw ang malaking model. Puwedeng ilang megabyte lang ang adapter.|adapter;fine-tuning
quantization of AI models|quantization ng AI model|Quantization stores a model's numbers with fewer bits, such as 4 instead of 16. The model gets smaller and faster on phones, with a small loss in quality.|Mas kaunting bit ang gamit ng quantization sa numero ng model, gaya ng 4 sa halip na 16. Lumiliit at bumibilis sa phone, may kaunting bawas sa kalidad.|Q4;GGUF
retrieval-augmented generation|=|RAG first searches your documents for useful passages, then gives them to the model to answer from. It lowers made-up answers and lets the AI use fresh or private data.|Hinahanap muna ng RAG ang kaugnay na bahagi ng dokumento, saka ibinibigay sa model para doon sumagot. Nababawasan ang gawa-gawa at nagagamit ang bago o pribadong datos.|RAG
an embedding|embedding sa AI|An embedding is a list of numbers that stands for the meaning of a text or image. Similar meanings get nearby numbers, which makes search by meaning possible.|Ang embedding ay listahan ng numero na kumakatawan sa kahulugan ng teksto o larawan. Magkalapit ang magkatulad ng kahulugan kaya nagiging posible ang paghahanap ayon sa kahulugan.|vector;semantic search
computer vision|=|Computer vision lets computers understand pictures and video, such as reading plates, unlocking phones by face or checking X-rays with a doctor.|Sa computer vision, nauunawaan ng computer ang larawan at video, gaya ng pagbasa ng plaka, pag-unlock sa mukha o pagsuri ng X-ray kasama ang doktor.|image recognition
natural language processing|=|Natural language processing lets computers work with human language: translating, searching, checking grammar and chatting.|Sa natural language processing, nagagamit ng computer ang wika ng tao: pagsasalin, paghahanap, pagsuri ng grammar at pakikipag-chat.|NLP
~speech recognition and text to speech|speech recognition at text to speech|Speech recognition turns voice into text. Text to speech does the reverse and reads text aloud.|Ginagawang teksto ng speech recognition ang boses. Kabaligtaran ang text to speech na binabasa nang malakas ang teksto.|voice typing
the Turing test|Turing test|In the Turing test a person chats with a hidden machine and human. If they cannot tell which is which, the machine passes. Alan Turing proposed it in 1950. It tests imitation, not true understanding.|Sa Turing test, nakikipag-chat ang tao sa nakatagong makina at tao. Pasado ang makina kung hindi matukoy. Inilahad ni Alan Turing noong 1950. Panggagaya ang sinusukat, hindi tunay na pag-unawa.|imitation game
~narrow AI and general AI|narrow AI at general AI|Narrow AI does certain tasks, like chess or translation. Artificial general intelligence would handle any task a person can; experts disagree on whether and when it will exist.|Tiyak na gawain ang kaya ng narrow AI, gaya ng chess o pagsasalin. Kahit anong kaya ng tao ang artificial general intelligence; hindi magkasundo ang eksperto kung kailan o kung mangyayari.|AGI
bias in AI|bias sa AI|AI bias is unfair results that come from unbalanced data or design, such as face recognition that fails more on some skin tones. Testing on many groups helps find it.|Ang AI bias ay hindi patas na resulta mula sa di-balanseng datos o disenyo, gaya ng face recognition na mas madalas magkamali sa ilang kulay ng balat. Nakikita ito sa pag-test sa maraming grupo.|fairness
AI ethics|=|AI ethics asks how to build and use AI fairly: privacy, consent, bias, honesty about AI use, and who is responsible when it is wrong.|Tinatanong ng AI ethics kung paano gawin at gamitin ang AI nang patas: privacy, pahintulot, bias, katapatan sa paggamit at kung sino ang may pananagutan.|responsible AI
an AI agent|AI agent|An AI agent is a program that plans steps and uses tools, like search or a calendar, to reach a goal. Keep a person checking actions that cost money or cannot be undone.|Ang AI agent ay programang nagpaplano ng hakbang at gumagamit ng tool, gaya ng search o kalendaryo. Dapat may taong sumusuri sa gawaing may bayad o hindi na mababawi.|agentic AI
on-device AI|=|On-device AI runs on your phone or laptop instead of a server. It works offline and keeps data private, but the models must be small.|Sa phone o laptop tumatakbo ang on-device AI, hindi sa server. Gumagana offline at pribado ang datos, pero dapat maliit ang model.|edge AI;local model
~on-device and cloud AI|on-device at cloud AI|On-device AI is private, offline and free per use but limited by the phone. Cloud AI is stronger but needs internet and sends your data to a company.|Pribado, offline at walang bayad bawat gamit ang on-device pero limitado ng phone. Mas malakas ang cloud AI pero kailangan ng internet at ipinapadala ang datos sa kumpanya.
an open-weight model|open-weight model|An open-weight model is one whose trained numbers can be downloaded and run by anyone under its license, like Qwen or Llama. The training data may still be secret.|Ang open-weight model ay may weight na puwedeng i-download at patakbuhin ayon sa lisensiya, gaya ng Qwen o Llama. Puwedeng lihim pa rin ang training data.|open source AI
"""

ACRONYMS = """
AI|Artificial Intelligence|software that does tasks linked with human thinking|software na gumagawa ng gawaing iniuugnay sa pag-iisip ng tao
ML|Machine Learning|programs that learn patterns from data|programang natututo ng pattern sa datos
LLM|Large Language Model|an AI trained on huge amounts of text|AI na sinanay sa napakaraming teksto
NLP|Natural Language Processing|computers working with human language|computer na gumagamit ng wika ng tao
AGI|Artificial General Intelligence|a still hypothetical AI that could do any mental task a person can|haka-haka pang AI na kaya ang anumang gawaing isip ng tao
GPT|Generative Pre-trained Transformer|OpenAI's family of language models|pamilya ng language model ng OpenAI
RAG|Retrieval-Augmented Generation|searching documents first, then answering from them|paghahanap muna sa dokumento bago sumagot
CNN sa AI|Convolutional Neural Network|a neural network good at images|neural network na mahusay sa larawan
RNN|Recurrent Neural Network|a neural network that reads sequences step by step|neural network na binabasa ang sunod-sunod nang paisa-isa
LSTM|Long Short-Term Memory|an RNN that remembers longer|RNN na mas matagal nakakaalala
GAN|Generative Adversarial Network|two networks that compete, one making fakes and one judging|dalawang network na nagtutunggali, isa gumagawa at isa sumusuri
SVM|Support Vector Machine|a method that separates groups with the widest gap|paraan na pinaghihiwalay ang grupo sa pinakamalawak na pagitan
KNN|K-Nearest Neighbors|a method that labels an item like its closest examples|paraan na tinatatakan ang item gaya ng pinakamalapit na halimbawa
PCA|Principal Component Analysis|squeezing many features into a few that keep most of the variation|pagsiksik ng maraming feature sa iilan na halos buo ang pagkakaiba
RLHF|Reinforcement Learning from Human Feedback|training a model with people's ratings of its answers|pagsasanay ng model gamit ang rating ng tao sa sagot
MSE|Mean Squared Error|the average of squared prediction mistakes|average ng squared na mali sa hula
MAE|Mean Absolute Error|the average size of prediction mistakes|average na laki ng mali sa hula
ROC curve|Receiver Operating Characteristic curve|a graph of true against false alarms for a classifier|graph ng tama laban sa maling alarma ng classifier
TPU|Tensor Processing Unit|Google's chip made for machine learning|chip ng Google para sa machine learning
CUDA|Compute Unified Device Architecture|Nvidia's platform for general computing on GPUs|platform ng Nvidia sa pangkalahatang kuwenta sa GPU
MoE|Mixture of Experts|a model that uses only some of its parts for each input|model na ilang bahagi lang ang gamit sa bawat input
TTS|Text to Speech|software that reads text aloud|software na binabasa nang malakas ang teksto
ASR|Automatic Speech Recognition|software that turns speech into text|software na ginagawang teksto ang salita
MCP sa AI|Model Context Protocol|an open standard for connecting AI apps to tools and data|open na pamantayan sa pagkonekta ng AI app sa tool at datos
EDA sa data|Exploratory Data Analysis|looking at data with summaries and charts before modeling|pagtingin sa datos gamit ang buod at chart bago gumawa ng model
"""

GLOSS = """
a dataset|a collection of examples or records used for study or training|koleksiyon ng halimbawa o tala para sa pag-aaral o training
a feature in machine learning|one input detail used to predict, like floor area for a house price|isang detalye na gamit sa hula, gaya ng sukat ng sahig sa presyo ng bahay
a label in machine learning|the correct answer attached to a training example|tamang sagot na nakakabit sa halimbawa
data labeling|adding correct answers to data so a model can learn|paglalagay ng tamang sagot sa datos para matuto ang model
data cleaning|correcting or removing wrong, missing and repeated records|pagtatama o pag-alis ng mali, kulang at ulit na tala
data augmentation|making extra training examples by small changes, like flipping photos|paggawa ng dagdag na halimbawa sa maliit na pagbabago, gaya ng pagbaligtad ng larawan
synthetic data|made-up data that copies real patterns, used when real data is scarce or private|gawang datos na ginagaya ang totoong pattern kapag kulang o pribado ang totoo
feature engineering|choosing and shaping inputs so a model learns better|pagpili at paghubog ng input para mas matuto ang model
a machine learning model|the trained result that turns inputs into predictions|resulta ng training na ginagawang hula ang input
a parameter in AI|a number inside a model that training adjusts|numero sa loob ng model na binabago ng training
a hyperparameter|a setting chosen before training, such as the learning rate|setting na pinipili bago mag-training, gaya ng learning rate
the learning rate|how big each training step is; too high misses, too low is slow|laki ng bawat hakbang ng training; lumalampas kung mataas, mabagal kung mababa
an epoch in training|one full pass through all the training data|isang buong daan sa lahat ng training data
a training batch|a small group of examples processed before the weights change|maliit na grupo ng halimbawa bago baguhin ang weight
a loss function|a formula that measures how wrong a model is|formula na sumusukat kung gaano kamali ang model
gradient descent|changing weights step by step in the direction that lowers the loss|unti-unting pagbabago ng weight sa direksiyong nagpapababa ng loss
backpropagation|working backward through a network to find how each weight affected the error|pagbalik sa network para malaman kung paano nakaapekto ang bawat weight sa mali
an artificial neuron|a unit that adds weighted inputs and passes the result through a function|yunit na nagdadagdag ng may-weight na input at pinadadaan sa function
a perceptron|the simplest neural network, a single unit that says yes or no|pinakasimpleng neural network, iisang yunit na oo o hindi ang sagot
an activation function|the function that lets a network learn curves, such as ReLU or sigmoid|function na nagpapahintulot matuto ng kurba ang network, gaya ng ReLU o sigmoid
ReLU|an activation function that keeps positive numbers and turns negatives to zero|activation function na pinananatili ang positibo at ginagawang zero ang negatibo
the softmax function|a function that turns scores into probabilities that add up to 1|function na ginagawang probability na may kabuuang 1 ang mga score
a hidden layer|a layer between a network's input and output|patong sa pagitan ng input at output ng network
dropout in neural networks|switching off random units in training to reduce overfitting|pagpatay ng random na yunit sa training para mabawasan ang overfitting
regularization|methods that keep a model simple so it works on new data|mga paraan para manatiling simple ang model at gumana sa bagong datos
early stopping|ending training when results on validation data stop improving|pagtigil ng training kapag hindi na humuhusay sa validation data
the vanishing gradient problem|when learning signals shrink through many layers so early layers barely learn|kapag lumiliit ang signal sa maraming patong kaya halos hindi natututo ang una
transfer learning|reusing a trained model as the start for a new task|paggamit ng nasanay nang model bilang simula ng bagong gawain
a foundation model|a large general model that can be adapted to many tasks|malaking pangkalahatang model na naiaangkop sa maraming gawain
a pre-trained model|a model already trained by others and ready to use or fine-tune|model na sinanay na ng iba at handang gamitin o i-fine-tune
a small language model|a language model light enough for phones or laptops|language model na magaan para sa phone o laptop
a multimodal model|a model that handles more than one kind of input, such as text and images|model na higit sa isang uri ng input, gaya ng teksto at larawan
a diffusion model|an image maker that starts with noise and cleans it step by step|gumagawa ng larawan na nagsisimula sa noise at unti-unting nililinis
text-to-image AI|AI that draws a picture from a written description|AI na gumuguhit ng larawan mula sa paglalarawan
zero-shot learning|doing a task without being given examples of it|paggawa ng gawain nang walang ibinigay na halimbawa
few-shot prompting|giving an AI a few examples in the prompt|pagbibigay ng ilang halimbawa sa prompt
chain-of-thought prompting|asking an AI to work through steps before its answer|pagpapagawa sa AI ng mga hakbang bago sumagot
prompt injection|text hidden in a page or file that tries to trick an AI into following it; apps should treat outside text as data|tekstong nakatago sa pahina o file na nanlilinlang sa AI; dapat ituring na datos lang ang mula sa labas
temperature in AI|a setting for randomness: low gives steady answers, high gives varied ones|setting ng pagka-random: pare-pareho kapag mababa, iba-iba kapag mataas
top-p sampling|choosing the next token only from the most likely group|pagpili ng susunod na token mula lang sa pinakamalamang na grupo
a tokenizer|the part that cuts text into tokens for a model|bahaging naghahati ng teksto sa token para sa model
a vector database|a database that finds items by meaning using embeddings|database na naghahanap ayon sa kahulugan gamit ang embedding
semantic search|search that matches meaning, not only exact words|paghahanap na tumutugma sa kahulugan, hindi lang sa salita
cosine similarity|a score of how close two vectors point in direction, used to compare embeddings|score kung gaano kalapit ang direksiyon ng dalawang vector, pang-compare ng embedding
knowledge distillation|training a small model to copy a larger one|pagsasanay ng maliit na model para gayahin ang mas malaki
model pruning|removing weights that matter little to make a model smaller|pag-alis ng weight na kaunti ang halaga para lumiit ang model
the GGUF format|a file format for running language models with llama.cpp on ordinary devices|format ng file para sa language model sa llama.cpp sa karaniwang device
llama.cpp|open-source software that runs language models on computers and phones|open-source na software na nagpapatakbo ng language model sa computer at phone
Hugging Face|a site where people share AI models, datasets and demos|site kung saan nagbabahagi ng AI model, dataset at demo
PyTorch|a widely used deep learning library, first released by Facebook in 2016|malawak na gamit na deep learning library, unang inilabas ng Facebook noong 2016
TensorFlow|Google's machine learning library, released in 2015|machine learning library ng Google, inilabas noong 2015
Keras|a simple way to build neural networks in Python|simpleng paraan ng paggawa ng neural network sa Python
scikit-learn|a Python library for classic machine learning|Python library para sa klasikong machine learning
Jupyter Notebook|a page that mixes code, results and notes, popular in data work|pahinang may code, resulta at notes, sikat sa data
Google Colab|free online notebooks with limited GPU time|libreng online na notebook na may limitadong GPU
Kaggle|a site for data science contests, datasets and lessons|site ng paligsahan, dataset at aralin sa data science
linear regression|fitting a straight line to predict a number|paglalagay ng tuwid na linya para hulaan ang numero
logistic regression|predicting the chance of yes or no|paghula ng tsansa ng oo o hindi
a decision tree|a model that asks yes-or-no questions in order until it reaches an answer|model na sunod-sunod na tanong na oo o hindi hanggang sa sagot
a random forest|many decision trees that vote together|maraming decision tree na sabay bumoboto
gradient boosting|building trees one after another, each correcting the last|paggawa ng tree nang sunod-sunod na itinatama ang nauna
a naive Bayes classifier|a fast method based on probabilities, long used for spam filters|mabilis na paraan batay sa probability, matagal gamit sa spam filter
k-means clustering|sorting unlabeled items into k groups around their centers|paggrupo ng item na walang label sa k na grupo ayon sa gitna
clustering in data|grouping similar items without given labels|paggrupo ng magkakatulad nang walang label
dimensionality reduction|reducing many features to fewer while keeping what matters|pagbawas ng maraming feature habang nananatili ang mahalaga
anomaly detection|finding unusual items, such as odd card payments|paghahanap ng kakaiba, gaya ng kakaibang bayad sa card
a recommendation system|software that suggests items based on you and similar users|software na nagmumungkahi batay sa iyo at sa katulad mong user
collaborative filtering|recommending what people with similar taste liked|pagrekomenda ng nagustuhan ng may katulad na hilig
time series forecasting|predicting future values from past ones, like monthly sales|paghula ng susunod mula sa nakaraan, gaya ng buwanang benta
sentiment analysis|telling whether a text sounds positive, negative or neutral|pagtukoy kung positibo, negatibo o neutral ang teksto
named entity recognition|finding names of people, places and dates in text|paghahanap ng pangalan ng tao, lugar at petsa sa teksto
machine translation|a computer turning text from one language into another|computer na nagsasalin ng teksto sa ibang wika
text summarization|making a short version of a long text|paggawa ng maikling bersyon ng mahabang teksto
object detection|finding and boxing things in a picture|paghahanap at pagkahon ng mga bagay sa larawan
image segmentation|marking which pixels belong to each object|pagmamarka kung aling pixel ang sa bawat bagay
facial recognition|matching a face with stored ones; it raises privacy and fairness concerns|pagtutugma ng mukha sa nakatago; may isyu sa privacy at pagkapatas
pose estimation|finding the position of body joints in a picture|paghahanap ng puwesto ng kasukasuan sa larawan
voice cloning|copying a person's voice with AI; ask consent and beware of scams|pagkopya ng boses gamit ang AI; humingi ng pahintulot at mag-ingat sa scam
a self-driving car|a vehicle that steers itself with sensors and AI, at different levels of human help|sasakyang kusang nagmamaneho gamit ang sensor at AI, may iba-ibang antas ng tulong ng tao
a wake word|the phrase that starts a voice assistant, like Hey Google|pariralang gumigising sa voice assistant, gaya ng Hey Google
an expert system|an older kind of AI made of rules written with experts|mas lumang uri ng AI na gawa sa tuntuning isinulat kasama ang eksperto
symbolic AI|AI built on rules and logic instead of learning from data|AI na nakabatay sa tuntunin at logic sa halip na matuto sa datos
fuzzy logic|logic that allows values between true and false, used in rice cookers and washing machines|logic na may pagitan ng totoo at mali, gamit sa rice cooker at washing machine
a genetic algorithm|a search method that improves solutions by mixing and changing the best ones|paraan ng paghahanap na pinahuhusay ang sagot sa paghalo at pagbago ng pinakamabuti
an AI winter|a period when interest and funding for AI dropped, as in the 1970s and late 1980s|panahong bumaba ang interes at pondo sa AI, gaya noong 1970s at huling 1980s
the Dartmouth workshop|the 1956 summer meeting that gave the field of AI its name|pagtitipon noong tag-init ng 1956 na nagbigay ng pangalan sa larangan ng AI
Deep Blue|the IBM computer that beat chess champion Garry Kasparov in 1997|computer ng IBM na tumalo kay Garry Kasparov sa chess noong 1997
AlphaGo|the DeepMind program that beat Go champion Lee Sedol in March 2016|programa ng DeepMind na tumalo kay Lee Sedol sa Go noong Marso 2016
AlphaFold|DeepMind's AI that predicts protein shapes; its makers shared the 2024 Nobel Prize in Chemistry|AI ng DeepMind na hinuhulaan ang hugis ng protina; kabahagi ang gumawa sa 2024 Nobel Prize in Chemistry
IBM Watson|the IBM system that won the quiz show Jeopardy! in 2011|system ng IBM na nanalo sa quiz show na Jeopardy! noong 2011
ELIZA|a 1966 chatbot that imitated a therapist by turning statements into questions|chatbot noong 1966 na ginaya ang therapist sa paggawang tanong ng sinasabi
ImageNet|a huge labeled photo collection that sped up computer vision|napakalaking koleksiyon ng larawang may label na nagpabilis sa computer vision
AlexNet|the 2012 neural network whose ImageNet win started the deep learning boom|neural network noong 2012 na nanalo sa ImageNet at nagsimula ng pagsikat ng deep learning
ChatGPT|OpenAI's chatbot, released on November 30, 2022|chatbot ng OpenAI, inilabas noong Nobyembre 30, 2022
Claude the AI assistant|Anthropic's AI assistant, first released in 2023|AI assistant ng Anthropic, unang inilabas noong 2023
Google Gemini|Google's family of AI models and its assistant, formerly Bard|pamilya ng AI model at assistant ng Google, dating Bard
Microsoft Copilot|Microsoft's AI assistant in Windows and Office apps|AI assistant ng Microsoft sa Windows at Office
GitHub Copilot|an AI helper that suggests code in the editor|AI na nagmumungkahi ng code sa editor
Llama models|Meta's family of open-weight language models|pamilya ng open-weight na language model ng Meta
Qwen models|Alibaba's family of open-weight language models|pamilya ng open-weight na language model ng Alibaba
Midjourney|a service that makes images from text descriptions|serbisyong gumagawa ng larawan mula sa teksto
Stable Diffusion|an open image generator released in 2022|open na gumagawa ng larawan, inilabas noong 2022
DALL-E|OpenAI's text-to-image model, first shown in 2021|text-to-image model ng OpenAI, unang ipinakita noong 2021
OpenAI|the US company behind ChatGPT, founded in 2015|kumpanya sa US sa likod ng ChatGPT, itinatag noong 2015
Anthropic|the US AI company behind Claude, founded in 2021|kumpanya ng AI sa US sa likod ng Claude, itinatag noong 2021
Google DeepMind|Google's AI research lab, begun as DeepMind in London in 2010|AI research lab ng Google, nagsimula bilang DeepMind sa London noong 2010
a confusion matrix|a table that counts a classifier's right and wrong answers by type|table na binibilang ang tama at mali ng classifier ayon sa uri
accuracy in machine learning|the share of all predictions that are right; misleading when one group is rare|bahagi ng lahat ng hula na tama; nakalilinlang kapag bihira ang isang grupo
~precision and recall|two scores: precision asks how many flagged items were right, recall how many of the right items were found|dalawang score: ilan sa tinukoy ang tama ang precision, ilan sa lahat ng tama ang nahanap ang recall
~false positives and false negatives|two kinds of mistakes: a false alarm, and a miss|dalawang uri ng mali: maling alarma, at nakaligtaan
cross-validation|testing a model several times on different slices of the data|ilang beses na pagsubok ng model sa iba-ibang hati ng datos
the bias-variance tradeoff|the balance between a model too simple and one too sensitive|balanse ng masyadong simpleng model at masyadong sensitibo
class imbalance|when one group has far more examples than another|kapag mas marami ang halimbawa ng isang grupo kaysa iba
data leakage in machine learning|when a model sees information in training that it would not have in real use|kapag nakakita ang model sa training ng impormasyong wala sa totoong gamit
model drift|when a model gets worse over time because the world changed|kapag humihina ang model sa tagal dahil nagbago ang mundo
explainable AI|methods that show why a model gave an answer|mga paraan na nagpapakita kung bakit iyon ang sagot ng model
the black box problem in AI|when even experts cannot easily say how a model decided|kapag kahit eksperto ay hirap sabihin kung paano nagpasya ang model
AI alignment|making AI systems follow what people really intend|paggawang sumusunod ang AI sa tunay na layunin ng tao
AI safety|work to prevent AI from causing harm by accident or misuse|gawain para hindi makapinsala ang AI sa aksidente o maling gamit
AI guardrails|limits and checks that keep an AI app from giving harmful output|mga limit at pagsusuri para hindi magbigay ng mapaminsalang output ang AI app
human in the loop|keeping a person to check or approve what an AI does|pagkakaroon ng taong sumusuri o nag-aaproba sa ginagawa ng AI
an AI watermark|a hidden mark that helps show content was made by AI|nakatagong marka na tumutulong magpakitang gawa ng AI ang laman
an AI detector|a tool that guesses if text is AI-made; it is often wrong and should not be the only proof|gamit na nanghuhula kung gawa ng AI ang teksto; madalas mali at hindi dapat nag-iisang patunay
the EU AI Act|the European Union's 2024 law that sets rules for AI by level of risk|batas ng European Union noong 2024 na nagtatakda ng tuntunin sa AI ayon sa panganib
AI slop|low-quality content made in bulk with AI|mababang kalidad na laman na maramihang ginawa ng AI
big data|data too large or fast for ordinary tools, often described by volume, velocity and variety|datos na masyadong malaki o mabilis para sa karaniwang gamit, inilalarawan sa volume, velocity at variety
data science|using statistics, code and subject knowledge to learn from data|paggamit ng statistics, code at kaalaman sa paksa para matuto sa datos
data mining|searching large data for useful patterns|paghahanap ng kapaki-pakinabang na pattern sa malaking datos
a data warehouse|a central store of cleaned company data for reports|sentrong imbakan ng nalinis na datos ng kumpanya para sa ulat
a data lake|a store that keeps raw data of all kinds until needed|imbakan ng hilaw na datos ng lahat ng uri hanggang kailanganin
an ETL process|extract, transform, load: moving data from sources into a store in clean form|extract, transform, load: paglipat ng datos mula sa source papunta sa imbakan nang malinis
data visualization|showing data as charts or maps so patterns are easy to see|pagpapakita ng datos bilang chart o mapa para madaling makita ang pattern
a dashboard in business|a screen of key numbers and charts updated regularly|screen ng mahahalagang numero at chart na regular na ina-update
Power BI|Microsoft's tool for reports and dashboards|gamit ng Microsoft sa report at dashboard
Tableau|a popular tool for making data visualizations|sikat na gamit sa data visualization
pandas in Python|a Python library for working with tables of data|Python library sa pagproseso ng table ng datos
NumPy|a Python library for fast math on arrays|Python library para sa mabilis na math sa array
business intelligence|turning company data into reports that help decisions|paggawa ng ulat mula sa datos ng kumpanya para makatulong sa desisyon
a machine learning engineer|a person who builds, ships and maintains models|taong gumagawa, naglalabas at nag-aalaga ng model
a data scientist|a person who studies data and builds models to answer questions|taong nag-aaral ng datos at gumagawa ng model para sumagot sa tanong
~a data analyst and a data scientist|two jobs: analysts explain what happened with reports, scientists also build models that predict|dalawang trabaho: ipinaliliwanag ng analyst ang nangyari sa ulat, gumagawa rin ng model na humuhula ang scientist
a data engineer|a person who builds the systems that collect and move data|taong gumagawa ng system na nangongolekta at naglilipat ng datos
MLOps|the practice of deploying and watching models in real use|gawain ng paglalabas at pagbabantay ng model sa totoong gamit
federated learning|training a shared model on many devices without gathering their raw data|pagsasanay ng iisang model sa maraming device nang hindi kinukuha ang hilaw na datos
differential privacy|adding careful noise to data so no one person can be singled out|pagdagdag ng maingat na noise sa datos para walang matukoy na tao
speculative decoding|speeding up a large model by letting a small one draft tokens first|pagpapabilis ng malaking model sa pagpapadraft muna sa maliit
a scaling law in AI|the pattern that models improve steadily with more data, size and computing|pattern na humuhusay ang model sa mas maraming datos, laki at kuwenta
a benchmark for AI|a shared test for comparing models; high scores do not promise good real use|pinagsasaluhang test para ihambing ang model; hindi tiyak na mahusay sa totoong gamit ang mataas
"""

INVENTIONS = """
perceptron_machine|the perceptron|perceptron|Frank Rosenblatt|Frank Rosenblatt|1958|It was an early neural network that learned to sort simple images.|Maagang neural network ito na natutong mag-uri ng simpleng larawan.
term_ai|the term artificial intelligence|salitang artificial intelligence|John McCarthy|John McCarthy|1955|He used it in the proposal for the 1956 Dartmouth workshop.|Ginamit niya ito sa panukala ng Dartmouth workshop noong 1956.
eliza_bot|the ELIZA chatbot|ELIZA chatbot|Joseph Weizenbaum|Joseph Weizenbaum|1966|He was surprised that people shared feelings with it.|Nagulat siya na nagbahagi ng damdamin dito ang mga tao.
transformer_paper|the transformer design|transformer|Ashish Vaswani and colleagues at Google|Ashish Vaswani at mga kasama sa Google|2017|The paper is titled Attention Is All You Need.|Attention Is All You Need ang pamagat ng papel.
gan_network|generative adversarial networks|generative adversarial networks|Ian Goodfellow and colleagues|Ian Goodfellow at mga kasama|2014|They made realistic fake images possible.|Naging posible ang makatotohanang pekeng larawan.
siri_assistant|the Siri voice assistant|Siri|a team from SRI International|grupo mula sa SRI International|2010|Apple bought it and put it in the iPhone 4S in 2011.|Binili ito ng Apple at inilagay sa iPhone 4S noong 2011.
alexa_assistant|the Alexa voice assistant|Alexa|Amazon|Amazon|2014|It arrived with the Echo speaker.|Dumating ito kasama ang Echo speaker.
word2vec|the word2vec method|word2vec|Tomas Mikolov and colleagues at Google|Tomas Mikolov at mga kasama sa Google|2013|It turns words into vectors that capture meaning.|Ginagawa nitong vector na may kahulugan ang salita.
lora_method|the LoRA method for fine-tuning|LoRA method|Edward Hu and colleagues at Microsoft|Edward Hu at mga kasama sa Microsoft|2021|It made fine-tuning large models much cheaper.|Naging mas mura ang fine-tuning ng malalaking model.
"""

PEOPLE = """
john_mccarthy|John McCarthy|1927–2011|was an American computer scientist who coined the term artificial intelligence and created the Lisp language|Amerikanong computer scientist na lumikha ng salitang artificial intelligence at ng wikang Lisp|Lisp
marvin_minsky|Marvin Minsky|1927–2016|was an American scientist who co-founded MIT's AI laboratory|Amerikanong siyentipiko na katuwang sa pagtatag ng AI laboratory ng MIT|MIT
geoffrey_hinton|Geoffrey Hinton|born 1947|is a British-Canadian scientist whose neural network work earned a share of the 2024 Nobel Prize in Physics|British-Canadian na siyentipiko na kabahagi sa 2024 Nobel Prize in Physics dahil sa neural network|deep learning;Nobel
yann_lecun|Yann LeCun|born 1960|is a French-American scientist who developed convolutional networks and shared the 2018 Turing Award|French-American na siyentipiko na bumuo ng convolutional network at kabahagi sa 2018 Turing Award|CNN
yoshua_bengio|Yoshua Bengio|born 1964|is a Canadian scientist and deep learning pioneer who shared the 2018 Turing Award|siyentipikong taga-Canada at pioneer ng deep learning na kabahagi sa 2018 Turing Award|deep learning
fei_fei_li|Fei-Fei Li|born 1976|is a Chinese-American scientist who led the ImageNet project|Chinese-American na siyentipiko na namuno sa ImageNet|ImageNet;computer vision
andrew_ng|Andrew Ng|born 1976|is a British-American scientist who co-founded Google Brain and Coursera and teaches popular machine learning courses|British-American na siyentipiko na katuwang sa Google Brain at Coursera at nagtuturo ng sikat na kurso sa machine learning|Coursera
demis_hassabis|Demis Hassabis|born 1976|is a British scientist who co-founded DeepMind and shared the 2024 Nobel Prize in Chemistry for AlphaFold|siyentipikong British na katuwang sa DeepMind at kabahagi sa 2024 Nobel Prize in Chemistry dahil sa AlphaFold|DeepMind;AlphaFold
sam_altman|Sam Altman|born 1985|is an American entrepreneur who co-founded OpenAI and became known worldwide after ChatGPT|Amerikanong negosyante na katuwang sa OpenAI at nakilala sa mundo pagkatapos ng ChatGPT|OpenAI
dario_amodei|Dario Amodei|born 1983|is an American scientist who co-founded the AI company Anthropic in 2021|Amerikanong siyentipiko na katuwang sa pagtatag ng Anthropic noong 2021|Anthropic
judea_pearl|Judea Pearl|born 1936|is an Israeli-American scientist who developed Bayesian networks and the study of cause and effect in AI|Israeli-American na siyentipiko na bumuo ng Bayesian network at pag-aaral ng sanhi at bunga sa AI|causality
joseph_weizenbaum|Joseph Weizenbaum|1923–2008|was a German-American scientist who wrote ELIZA and later warned against trusting computers too much|German-American na siyentipiko na sumulat ng ELIZA at kalaunan ay nagbabala sa sobrang tiwala sa computer|ELIZA
"""

FACTS = """
how_ai_learns|how|How does AI learn? ; How is an AI trained?|Paano natututo ang AI? ; Paano sinasanay ang AI?|It sees many examples, makes a guess, measures the error and changes its numbers a little, over and over. It does not learn like a person or remember every example.|Tumitingin ito sa maraming halimbawa, humuhula, sinusukat ang mali at bahagyang binabago ang numero nito, paulit-ulit. Hindi ito natututo gaya ng tao.|training
ai_examples_daily|what|What are examples of AI in daily life? ; Where is AI used every day?|Ano ang halimbawa ng AI sa araw-araw? ; Saan ginagamit ang AI araw-araw?|Phone face unlock, map routes, spam filters, video recommendations, translation, voice typing and fraud alerts from banks.|Face unlock ng phone, ruta sa mapa, spam filter, rekomendasyon ng video, pagsasalin, voice typing at fraud alert ng bangko.|uses of AI
ai_conscious|what|Is AI conscious? ; Does AI have feelings?|May malay ba ang AI? ; May damdamin ba ang AI?|There is no accepted evidence that AI is conscious or feels. It can write about feelings because it learned from human text. Scientists still debate what consciousness is.|Walang tinatanggap na ebidensiya na may malay o damdamin ang AI. Nakasusulat ito tungkol sa damdamin dahil natuto sa sulat ng tao. Pinagtatalunan pa ng siyentipiko kung ano ang malay.|sentient|as_of=2026-12
ai_replace_jobs|what|Will AI take jobs? ; Which jobs will AI replace?|Mawawalan ba ng trabaho dahil sa AI? ; Anong trabaho ang papalitan ng AI?|AI is changing tasks more than whole jobs. Routine writing, data entry and basic support are most exposed. Skills in judgment, people, hands-on work and using AI well help. Forecasts differ widely.|Mas maraming gawain kaysa buong trabaho ang binabago ng AI. Pinakaapektado ang paulit-ulit na sulat, data entry at simpleng support. Tulong ang pagpapasya, pakikitungo, gawaing-kamay at mahusay na paggamit ng AI.|future of work|as_of=2026-12
ai_school_cheating|what|Is using AI for homework cheating? ; Can I use ChatGPT for school?|Pandaraya ba ang paggamit ng AI sa assignment? ; Puwede bang gamitin ang ChatGPT sa school?|It depends on your teacher's rules. Using it to explain or quiz you is usually fine; handing in its text as yours is not. Ask first and say when you used it.|Depende sa tuntunin ng guro. Karaniwang ayos ang magpaliwanag o mag-quiz; hindi ang ipasa ang gawa nito bilang sa iyo. Magtanong muna at sabihin kung ginamit.|homework
ai_private_info|what|Is it safe to share private information with AI? ; What should I not tell a chatbot?|Ligtas bang magbigay ng pribadong impormasyon sa AI? ; Ano ang hindi dapat sabihin sa chatbot?|Do not type passwords, ID or card numbers, or other people's secrets into online chatbots. Chats may be stored and reviewed. Check the privacy settings.|Huwag i-type ang password, numero ng ID o card, o lihim ng iba sa online na chatbot. Puwedeng naka-imbak at nasusuri ang chat. Tingnan ang privacy settings.|chatbot privacy
check_ai_answer|how|How do you check if an AI answer is correct? ; Can I trust AI answers?|Paano malalaman kung tama ang sagot ng AI? ; Mapagkakatiwalaan ba ang sagot ng AI?|Ask for its source and open it, compare with an official site, redo the math, and be extra careful with health, law, money and recent news.|Hingin ang source at buksan ito, ihambing sa opisyal na site, ulitin ang kuwenta, at mas mag-ingat sa kalusugan, batas, pera at bagong balita.|verify AI
spot_ai_images|how|How do you spot an AI-generated image? ; Is this picture AI?|Paano makita kung gawa ng AI ang larawan? ; AI ba ang larawan?|Look for odd hands, text, reflections and backgrounds, then search the image and its source. Newer images may show no flaws, so where it came from matters most.|Tingnan ang kakaibang kamay, teksto, repleksiyon at background, saka i-search ang larawan at pinagmulan. Puwedeng walang mali ang bago kaya pinakamahalaga kung saan galing.|fake image
learn_ai_beginner|how|How do I start learning AI? ; AI for beginners|Paano magsimulang mag-aral ng AI? ; AI para sa baguhan|Learn Python, basic statistics and linear algebra, then a beginner machine learning course. Make small projects with real data and show them on GitHub.|Mag-aral ng Python, batayang statistics at linear algebra, saka panimulang kurso sa machine learning. Gumawa ng maliit na proyekto sa totoong datos at ipakita sa GitHub.|study AI
ai_need_math|what|Do you need math to learn AI? ; What math is used in machine learning?|Kailangan ba ng math sa AI? ; Anong math ang gamit sa machine learning?|You can use AI tools without it. To build models, linear algebra, calculus, probability and statistics help you see why things work or fail.|Magagamit ang AI tool kahit wala nito. Sa paggawa ng model, tulong ang linear algebra, calculus, probability at statistics para maunawaan kung bakit gumagana o hindi.|math for AI
why_gpu_ai|why|Why does AI need GPUs? ; Why are GPUs used for AI?|Bakit GPU ang gamit sa AI? ; Bakit kailangan ng GPU ang AI?|Neural networks are mostly huge matrix multiplications. A GPU does thousands of these small sums at once, much faster than a CPU.|Karamihan ng neural network ay malalaking matrix multiplication. Libo-libong maliliit na kuwenta ang sabay na ginagawa ng GPU, mas mabilis kaysa CPU.|graphics card AI
ai_energy_use|how|How much energy does AI use? ; Does AI use a lot of electricity?|Malakas ba sa kuryente ang AI? ; Gaano karaming kuryente ang gamit ng AI?|One chat reply uses little, but training large models and serving millions of people uses much power and cooling water in data centers. Exact figures vary by model and are often not published.|Kaunti ang isang sagot sa chat, pero malakas sa kuryente at tubig na pampalamig ang training at pagsisilbi sa milyon-milyon. Iba-iba ang numero at madalas hindi inilalathala.|data center
ai_robot_difference|compare|What is the difference between AI and a robot? ; AI vs robot|Ano ang pagkakaiba ng AI at robot? ; AI o robot?|AI is software that makes decisions. A robot is a machine that moves and acts. A robot may use AI, and most AI has no body.|Software na nagpapasya ang AI. Makinang gumagalaw ang robot. Puwedeng may AI ang robot, at walang katawan ang karamihan ng AI.|robots
chatbot_forgets|why|Why does a chatbot forget what I said? ; Why does AI forget earlier messages?|Bakit nakakalimot ang chatbot? ; Bakit nalilimutan ng AI ang sinabi ko?|A model reads only a limited amount of text at a time. Older messages drop out unless the app saves notes and brings them back.|Limitado ang tekstong nababasa ng model sa isang pagkakataon. Nawawala ang luma maliban kung may memory ang app na ibinabalik ito.|context limit
same_question_diff_answer|why|Why does AI give different answers to the same question? ; AI answers change every time|Bakit iba-iba ang sagot ng AI sa parehong tanong? ; Bakit nagbabago ang sagot ng AI?|Models pick words with some randomness so replies sound natural. Small changes in wording or chat history also matter. A lower temperature makes answers steadier.|May pagka-random ang pagpili ng salita para natural ang sagot. May epekto rin ang maliit na pagbabago sa tanong o history. Mas pare-pareho sa mababang temperature.|random answers
ai_counting_letters|why|Why is AI bad at counting letters? ; Why does AI make spelling mistakes in counting?|Bakit mahina ang AI sa pagbilang ng letra? ; Bakit mali ang bilang ng AI sa letra?|It reads tokens, not single letters, so a word may look like one or two pieces. Asking it to spell the word out first, or using code, helps.|Token ang binabasa nito, hindi letra, kaya parang isa o dalawang piraso lang ang salita. Tulong ang ipabaybay muna ang salita o gumamit ng code.|strawberry
ai_doctor|what|Can AI replace a doctor? ; Is it safe to ask AI about health?|Puwede bang palitan ng AI ang doktor? ; Ligtas bang magtanong sa AI tungkol sa kalusugan?|No. AI can explain terms and help prepare questions, but it cannot examine you and can be wrong. For symptoms or medicines, see a health professional.|Hindi. Nakapagpapaliwanag ang AI ng salita at nakatutulong maghanda ng tanong, pero hindi ka nito masusuri at puwedeng magkamali. Sa sintomas o gamot, magpatingin sa propesyonal.|health AI
ai_copyright|what|Who owns AI-generated art? ; Is AI art copyrighted?|Sino ang may-ari ng gawa ng AI? ; May copyright ba ang AI art?|Rules differ by country. In the US, work made only by AI with no human authorship cannot be registered. Read the tool's terms, and avoid copying a living artist's work.|Iba-iba sa bawat bansa. Sa US, hindi mairerehistro ang purong gawa ng AI na walang may-akdang tao. Basahin ang terms ng tool at iwasang gayahin ang gawa ng buhay na artist.|AI art|as_of=2026-12
offline_ai_phone|what|Can AI run on a phone without internet? ; Offline AI on Android|Gumagana ba ang AI sa phone nang walang internet? ; May offline AI ba sa Android?|Yes. Small quantized models run on phones with enough RAM. They are private but slower and less capable than large cloud models.|Oo. Tumatakbo ang maliliit na quantized model sa phone na sapat ang RAM. Pribado pero mas mabagal at mas mahina kaysa malalaking model sa cloud.|local AI
better_prompts|how|How do you write a good AI prompt? ; Tips for better prompts|Paano sumulat ng magandang prompt? ; Tip para sa mas magandang prompt|Say who it is for, what you want, the length and format, and paste the needed facts. Give one example, then ask for changes instead of starting over.|Sabihin kung para kanino, ano ang gusto, haba at format, at ilagay ang kailangang datos. Magbigay ng isang halimbawa, saka humingi ng pagbabago sa halip na umulit.|write prompts
ai_first_program|when|When did AI start? ; Who started artificial intelligence?|Kailan nagsimula ang AI? ; Sino ang nagsimula ng artificial intelligence?|The field got its name at the 1956 Dartmouth workshop led by John McCarthy, Marvin Minsky, Claude Shannon and Nathaniel Rochester. Turing's 1950 paper came before it.|Nakuha ng larangan ang pangalan sa Dartmouth workshop noong 1956 nina John McCarthy, Marvin Minsky, Claude Shannon at Nathaniel Rochester. Nauna ang papel ni Turing noong 1950.|history of AI
ai_teaching_use|how|How can students use AI to study? ; Use AI for studying|Paano gamitin ang AI sa pag-aaral? ; Paano makatutulong ang AI sa estudyante?|Ask it to explain in simpler words, make practice questions, check your own summary or quiz you. Do the thinking first and check facts in your book.|Ipapaliwanag sa mas simpleng salita, magpagawa ng practice question, ipasuri ang sariling buod o magpa-quiz. Mag-isip muna at i-check ang facts sa libro.|study with AI
ai_music_video|what|Can AI make music and videos? ; AI video generators|Kaya bang gumawa ng AI ng kanta at video? ; Ano ang AI video generator?|Yes, some tools make songs, voices and short clips from text. Label the result as AI, get consent before using a real person's face or voice, and check the license.|Oo, may tool na gumagawa ng kanta, boses at maikling clip mula sa teksto. Sabihing gawa ng AI, humingi ng pahintulot bago gamitin ang mukha o boses ng totoong tao, at tingnan ang lisensiya.|AI video
"""
