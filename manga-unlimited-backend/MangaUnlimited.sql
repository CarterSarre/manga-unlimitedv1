USE MangaUnlimitedDB;
CREATE TABLE manga (
	manga_id INT IDENTITY(100, 1) PRIMARY KEY,
	title VARCHAR(255) NOT NULL,
	author VARCHAR(255) NOT NULL,
	genre VARCHAR(255) NOT NULL,
	synopsis TEXT,
	publish_Date DATE,
	cover_image VARCHAR(255) NOT NULL,
	rating DECIMAL(2, 1)
);
CREATE TABLE volume (
	volume_id INT IDENTITY(100, 1) PRIMARY KEY,
	manga_id INT REFERENCES manga (manga_id),
	title VARCHAR(255) NOT NULL,
	author VARCHAR(255) NOT NULL,
	genre VARCHAR(255) NOT NULL,
	synopsis TEXT,
	status VARCHAR(50),
	cover_image VARCHAR(255) NOT NULL,
	rating DECIMAL(2, 1)
);
CREATE TABLE users (
	user_id INT IDENTITY(100, 1) PRIMARY KEY,
	username VARCHAR(255) NOT NULL,
	email VARCHAR(255) NOT NULL,
	password VARCHAR(255) NOT NULL,
);
CREATE TABLE collection (
	user_id INT REFERENCES users (user_id),
	manga_id INT REFERENCES manga (manga_id),
	PRIMARY KEY (user_id, manga_id)
);
CREATE TABLE user_ratings_manga (
	rating_id INT IDENTITY(100, 1) PRIMARY KEY,
	user_id INT REFERENCES users (user_id),
	manga_id INT REFERENCES manga (manga_id),
	rating DECIMAL(2, 1),
	UNIQUE (user_id, manga_id)
);
CREATE TABLE user_ratings_volume (
	rating_id INT IDENTITY(100, 1) PRIMARY KEY,
	user_id INT REFERENCES users (user_id),
	volume_id INT REFERENCES volume (volume_id),
	rating DECIMAL(2, 1),
	UNIQUE (user_id, volume_id)
);
CREATE TABLE volume_comments (
	comment_id INT IDENTITY(100, 1) PRIMARY KEY,
	volume_id INT REFERENCES volume (volume_id),
	user_id INT REFERENCES users (user_id),
	comment VARCHAR(255) NOT NULL,
	date_posted DATE
);
CREATE TABLE fourm_post (
	post_id INT IDENTITY(100, 1) PRIMARY KEY,
	user_id INT REFERENCES users (user_id),
	title VARCHAR(50) NOT NULL,
	description VARCHAR(300) NOT NULL,
	date_posted DATE
);
CREATE TABLE fourm_comment (
	comment_id INT IDENTITY(100, 1) PRIMARY KEY,
	post_id INT REFERENCES fourm_post (post_id),
	user_id INT REFERENCES users (user_id),
	comment VARCHAR(300) NOT NULL,
	date_posted DATE
);
INSERT INTO manga (
		title,
		author,
		genre,
		synopsis,
		publish_Date,
		cover_image,
		rating
	)
VALUES (
		'One Piece',
		'Eiichiro Oda',
		'Adventure, Fantasy, Action',
		'Gol D. Roger, a man referred to as the "Pirate King," is set to be executed by the World Government. But just before his demise, he confirms the existence of a great treasure, One Piece, located somewhere within the vast ocean known as the Grand Line. Announcing that One Piece can be claimed by anyone worthy enough to reach it, the Pirate King is executed and the Great Age of Pirates begins.
		Twenty-two years later, a young man by the name of Monkey D. Luffy is ready to embark on his own adventure, searching for One Piece and striving to become the new Pirate King. Armed with just a straw hat, a small boat, and an elastic body, he sets out on a fantastic journey to gather his own crew and a worthy ship that will take them across the Grand Line to claim the greatest status on the high seas.',
		'1997-07-22',
		'.jpg',
		NULL
	);

INSERT INTO manga (
		title,
		author,
		genre,
		synopsis,
		publish_Date,
		cover_image,
		rating
	)
VALUES (
		'Berserk',
		'Kentaro Miura',
		'Dark Fantasy, Epic Fantasy, Sword and Sorcery',
		'The "Black Swordsman," once a mercenary, now seeks revenge. Despite a turbulent childhood, Guts finally trusts and respects someone, only to have them betray him by taking away everything that matters for their own selfish desires. Branded for death, Guts now spends his days being chased by demonic entities.
		With his unyielding will, imposing strength, and a monstrous sword, Guts embarks on a harrowing journey of misfortune, undeterred by death itself. His sole goal is to take the head of the one who robbed him and his loved ones of their humanity.',
		'1989-08-25',
		'.jpg',
		NULL
	);

INSERT INTO manga (
		title,
		author,
		genre,
		synopsis,
		publish_Date,
		cover_image,
		rating
)
VALUES (
		'Attack on Titan',
		'Hajime Isayama',
		'Action, Dark Fantasy, Science Fiction',
		'In this science fiction tale set in a post-apocalyptic world, humanity is in ruins following the onslaught of colossal humanoid creatures known as Titans. The origins and motivations of these beasts remain shrouded in mystery as they relentlessly feed on human flesh. With an apparent lack of intelligence, they have ravaged the planet for years, decimating all in their path. The remaining remnants of mankind have sought refuge within a colossal city encircled by three towering walls, believing them to provide adequate protection from the Titans. However, everything is about to change with the arrival of a colossal Titan.',
		'2009-09-09',
		'.jpg',
		NULL
);

INSERT INTO manga (
		title,
		author,
		genre,
		synopsis,
		publish_Date,
		cover_image,
		rating
)
VALUES (
		'One Punch Man',
		'One',
		'Action, Comedy, Superhero',
		'The protagonist of this fresh action-comedy goes by the name of Saitama, and at first glance, he appears to be nothing special. His unremarkable appearance and apathetic demeanor seem to suggest that he is just an ordinary young man. However, this couldnt be further from the truth since Saitama is actually a superhero who craves a worthy adversary. Unfortunately, he defeats each of his foes with just one punch, leaving him searching for a more formidable villain. Accompany Saitama on his amusing adventures as he hunts for new adversaries to battle!',
		'2012-06-14',
		'.jpg',
		NULL
);

INSERT INTO manga (
		title,
		author,
		genre,
		synopsis,
		publish_Date,
		cover_image,
		rating
)
VALUES (
		'Chainsaw Man',
		'Tatsuki Fujimoto',
		'Action, Comedy Horror, Dark Fantasy',
		'Denjis dreams of a peaceful life with his beloved were shattered by the cruel reality he faced. He found himself entangled in the dangerous underworld, owing a debt to the yakuza who forced him to slaughter devils to make a living. Using Pochita, his loyal pet, as a deadly weapon, Denji fought battles against devils connected to the yakuza.
		His life came to an abrupt end one day when he fought a devil with yakuza connections. But fate took a twist when Pochita merged with his dead body, granting him the power of the chainsaw devil. Equipped with the ability to transform his body into the menacing blades of a chainsaw, Denji promised to take revenge against those who had wronged him.
		Impressed by his exceptional combat skills, the devil hunters responsible for maintaining public safety offered him the opportunity to join their team. With abundant resources and unwavering support, Denji was poised to tackle even the most daunting foes, coming a step closer to fulfilling his youthful aspirations. Unwavering in his determination to achieve his desires, Denji vowed to stop at nothing.',
		'2018-12-03',
		'.jpg',
		NULL
);

INSERT INTO manga (
		title,
		author,
		genre,
		synopsis,
		publish_Date,
		cover_image,
		rating
)
VALUES (
		'Sakamoto Days',
		'Yuto Suzuki',
		'Action, Comedy',
		'Tarou Sakamoto was revered as the ultimate assassin who dominated the underworld with his commanding presence. However, his life took an unexpected turn when he fell in love. In a bid to start afresh, he bid farewell to his criminal ways and settled down as a humble store clerk.
		Though Sakamoto was intent on leading a reformed life, his unsavory past continued to haunt him. He was relentlessly hounded by his former foes and accomplices, who were skeptical about his transformation and constantly threatened to derail his progress. The situation left Sakamoto stranded- he was unable to resort to his old ways of dealing with danger and was forced to rely on his wit and cunning to safeguard himself, his loved ones and the society he had come to cherish.',
		'2020-11-21',
		'.jpg',
		NULL
);

INSERT INTO manga (
		title,
		author,
		genre,
		synopsis,
		publish_Date,
		cover_image,
		rating
)
VALUES (
		'Jujutsu Kaisen',
		'Gege Akutami',
		'Adventure, Dark Fantasy, Supernatural',
		'Unbeknownst to many, an ancient war wages on between humanity and supernatural beasts dubbed "Curses". Striking from the shadows, these monsters wreak havoc on society, but the "Jujutsu" sorcerers have the mystical prowess to combat them. When Yuuji Itadori, a high school student, unwittingly stumbles upon a dry finger belonging to the mythical Curse Sukuna Ryoumen, he finds himself embroiled in this bloody battle.
		In a desperate attempt to escape the Curses clutches, Yuuji uses the fingers energy to defend himself, inadvertently gaining power to fend off the Curses but also unleashing the malicious Sukuna back into the world. Though Yuuji is able to keep Sukuna contained within his body, the Jujutsu world deems him a dangerous, high-level Curse that must be eradicated.
		Sentenced to death, Yuuji meets Satoru Gojou, a teacher at Jujutsu High School, who offers an alternative. As a unique vessel to Sukuna, Yuujis death would spell the end of the demon as well. To achieve this, Yuuji must consume Sukunas remaining parts, which will guarantee his execution and ensure the eradication of the malevolent force. As a way to protect the world and have some semblance of a life, Yuuji enrolls in Jujutsu High and thrusts himself into the ruthless and unforgiving battlefield.',
		'2018-03-05',
		'.jpg',
		NULL
);

INSERT INTO manga (
		title,
		author,
		genre,
		synopsis,
		publish_Date,
		cover_image,
		rating
)
VALUES (
		'My Hero Academia',
		'Kohei Horikoshi',
		'Adventure, Science Fantasy, Superhero',
		'As a young boy, Izuku Midoriya came to a profound realization that the world was unfair. Only twenty percent of Earths population possessed "quirks," unique abilities that enabled them to pursue superhero aspirations from childhood. Despite being born without one, Izuku refused to abandon his dream of becoming a hero and set his sights on the prestigious UA High, where the worlds top heroes are trained.
		Everything changed for Izuku after he met his number one superhero and role model, All Might. Inheriting All Mights exceptional abilities, Izuku gained entry into his dream school and resolved to undergo vigorous training. Although the journey ahead will be tough, Izuku is determined to succeed and become the next great hero, ensuring justice for all.',
		'2014-07-07',
		'.jpg',
		NULL
);

INSERT INTO manga (
		title,
		author,
		genre,
		synopsis,
		publish_Date,
		cover_image,
		rating
)
VALUES (
		'Dragon Ball',
		'Akira Toriyama',
		'Adventure, Fantasy Comedy, Martial Arts',
		'The tale of Dragon Ball chronicles the life of Son Goku, from his youthful years to his adulthood, as he undergoes rigorous martial arts training and travels across the land in pursuit of the Dragon Balls, fabled orbs that offer the power to summon a benevolent dragon capable of granting any desire. During his quest, Goku cultivates meaningful relationships with numerous companions, while simultaneously facing off against a diverse assortment of villains, all of whom covet the Dragon Balls for their own reasons. Over time, Goku asserts himself as the most formidable warrior within the cosmos.',
		'1984-11-20',
		'.jpg',
		NULL
);

INSERT INTO manga (
		title,
		author,
		genre,
		synopsis,
		publish_Date,
		cover_image,
		rating
)
VALUES (
		'Bleach',
		'Tite Kubo',
		'Adventure, Martial Arts, Supernatural',
		'Despite always being able to see ghosts, Ichigo Kurosakis life changes drastically after encountering Rukia Kuchiki, a member of the mysterious Soul Society who grants him her powers to save his family from a Hollow, only to be completely absorbed by Ichigo. As a newly appointed Soul Reaper, Ichigo is tasked with protecting the innocent from dangerous spirits and helping lost spirits find peace, all while Rukia regains her powers.',
		'2001-08-07',
		'.jpg',
		NULL
);

INSERT INTO manga (
		title,
		author,
		genre,
		synopsis,
		publish_Date,
		cover_image,
		rating
)
VALUES (
		'Death Note',
		'Tsugumi Ohba',
		'Mystery, Psychological Thriller, Supernatural Thriller',
		'Ryuk, a god of death, throws his Death Note into the human world out of pure amusement. Light Yagami, a smart high school student from Japan, finds the note and reads a menacing message: anyone whose name is written in it will die. Light finds it fascinating and tests its power by writing a criminals name, who dies soon after.
		Understanding the Death Notes immense potential, Light begins to commit hideous murders under the name "Kira." He declares that he will eradicate criminals and shape a flawless world with no wrongdoing. But the authorities catch on, enlisting the help of L, a brilliant detective, to reveal the culprit.
		The gripping story of Death Note follows the intense clash between Light and L, as they confront each other using their sharp minds, shaping the future of the world.',
		'2003-12-01',
		'.jpg',
		NULL
);

INSERT INTO manga (
		title,
		author,
		genre,
		synopsis,
		publish_Date,
		cover_image,
		rating
)
VALUES (
		'Solo Leveling',
		'Chugong',
		'Action, Fantasy',
		'Sung Jinwoo, also known as "the weakest hunter of all mankind," resides in a world full of awakened beings known as "Hunters" whose sole purpose is to protect humanity by battling deadly monsters. Jinwoo struggles to survive in this world, faced with constant threats. However, after a brutal encounter leaves his party and his life in danger, he is chosen by a mysterious System as its only player. This is a rare opportunity for Jinwoo to level up his abilities beyond known limits. Join Jinwoo on his journey as he faces increasingly stronger enemies, both human and monster, to uncover the secrets hidden within the dungeons and push his abilities to the ultimate extent.',
		'2018-03-03',
		'.jpg',
		NULL
);

INSERT INTO manga (
    title,
    author,
    genre,
    synopsis,
    publish_Date,
    cover_image,
    rating
)
VALUES (
    'Tokyo Ghoul',
    'Sui Ishida',
    'Dark Fantasy, Supernatural Thriller',
    'Beneath the shadows of Tokyo lies a horde of terrifying creatures known as "ghouls". These malevolent beings survive by feeding on humans, attacking under the cover of darkness. The Commission of Counter Ghoul (CCG) was established to protect the people and eradicate the ghouls, but identifying them is a challenge, as they blend in with society by pretending to be human. Caught off-guard, Ken Kaneki - a university freshman - unwittingly becomes a part of the world of ghouls and humans when he discovers that his date is, in fact, a ghoul who wants to eat him.
	Kaneki survives the near-fatal attack and undergoes surgery but finds out that he has become a half-ghoul. As his hunger for human flesh escalates and he struggles to fulfill it by conventional means, he befriends some friendly ghouls who run a coffee shop and help him adjust to his new life. However, his newfound peace is short-lived as Kaneki gets caught in the middle of a war between his friends and the CCGs forces, whilst ghouls from all over Tokyo show interest in him.',           -- synopsis
    '2011-09-08',
    '',
    NULL
);

INSERT INTO manga (
    title,
    author,
    genre,
    synopsis,
    publish_Date,
    cover_image,
    rating
)
VALUES (
    'Naruto',           
    'Masashi Kishimoto',           
    'Adventure, Fantasy Comedy, Martial Arts', 
    'Despite Naruto Uzumakis persistent proclamation that he will someday hold the esteemed title of Hokage, bestowed only upon the greatest ninja in the Village Hidden in Leaves, his fellow villagers refuse to take him seriously. Since birth, they have ostracized and mocked him, not because of his playful nature, sharp tongue, or lack of skill in ninja techniques, but due to the presence of a demon living within him. Prior to his birth, a fearsome and lethal Nine-Tailed Fox had wreaked havoc on the village, prompting the Fourth Hokage to sacrifice himself to seal the demon inside the infant Naruto.
When Naruto is subsequently appointed to Team 7, alongside new comrades Sasuke Uchiha and Sakura Haruno under the tutelage of veteran ninja Kakashi Hatake, he is forced to cooperate with others for the first time. Through rigorous training and taking on tough challenges, Naruto must grasp the value of teamwork and create his own path to be recognized as a full-fledged ninja by his village.',           -- synopsis
    '1999-09-21', 
    '',        
    NULL       
);

INSERT INTO manga (
    title,
    author,
    genre,
    synopsis,
    publish_Date,
    cover_image,
    rating
)
VALUES (
    'Vagabond',          
    'Takehiko Inoue',          
    'Epic, Historical, Martial Arts',        
    'A young man named Shinmen Takezou in 16th-century Japan is known for his aggressive nature and rough appearance. He and his friend, Matahachi Honiden, run away from their village seeking a grander life and join the Toyotomi army. However, their dreams of glory are crushed when the Toyotomi suffer a massive defeat at the Battle of Sekigahara, and they barely survive.
	Separated from his friend, Shinmen returns home to inform the Honiden family of Matahachis survival but is mistaken for a murderer due to his violent past. He is captured, strung up on a tree, and left to die. A traveling monk, Takuan Soho, takes pity on him and gives him a new name, Musashi Miyamoto, to escape capture.
	Vagabond retells the story of Musashi Miyamoto, a renowned swordsman in Japan who aspires to be "Invincible Under the Heavens." He grows from a swordsman with a one-track mind to a warrior who realizes the significance of close friends, self-reflection, and life itself.',           -- synopsis
    '1998-09-03',        
    '',          
    NULL        
);

INSERT INTO manga (
    title,
    author,
    genre,
    synopsis,
    publish_Date,
    cover_image,
    rating
)
VALUES (       
    'Vinland Saga',           
    'Makoto Yukimura',          
    'Adventure, Epic, Historical',          
    'Thorfinn has earned a notable reputation as one of the most skilled warriors in the group of mercenaries under the leadership of the cunning Askeladd. Despite being the son of one of the Vikings greatest fighters, Thorfinns motivations for joining the crew are not for the spoils of war, but rather to seek revenge for the great tragedy inflicted upon his family by killing Askeladd in a fair fight. Though he is not yet capable of accomplishing his ultimate goal, Thorfinn continues to hone his skills on the battlefield alongside the warlike Danes who derive pleasure from their killing sprees.
	In a twist of fate, Askeladd devises a daring plan after learning that the Danish prince, Canute, has been captured. The success of his plan will determine the next King of England and drastically alter the fates of Thorfinn, Canute, and himself. Set in 11th-century Europe, Vinland Saga exposes a world of senseless violence, insanity, and injustice – a dream come true for those who revel in battle but a living nightmare for those who must endure it.',          
    '2005-04-13',        
    '',           
    NULL          
);

INSERT INTO manga (
    title,
    author,
    genre,
    synopsis,
    publish_Date,
    cover_image,
    rating
)
VALUES (       
    'Spy × Family',           
    'Tatsuya Endo',          
    'Action, Spy Comedy',          
    'Known as "Twilight," the master spy of Westalis is willing to undertake any mission in the name of peace. His current task is investigating Donovan Desmond, a politician from the neighboring country Ostania, in order to thwart extremist plans to start a war. In order to infiltrate Desmonds sons school, Eden Academy, Twilight faces his toughest challenge yet: creating a fake family.
	Taking in Anya, an orphan, as his fake daughter and prospective student at Eden Academy, Twilight also recruits Yor Briar, an absent-minded office worker who needs a false partner for her own reasons. But unbeknownst to Twilight, Yor is also a skilled assassin known as "Thorn Princess." Anya herself is not what she seems, possessing the ability to read minds due to secret experiments.
	Under the guise of "The Forgers," the spy, the assassin, and the esper must play their respective roles as husband, wife, and daughter while carrying out their individual objectives. As they navigate their fabricated family dynamic, they gradually learn that a true family is not just about blood relations.',          
    '2019-03-25',        
    '',           
    NULL          
);

INSERT INTO manga (
    title,
    author,
    genre,
    synopsis,
    publish_Date,
    cover_image,
    rating
)
VALUES (       
    'Fullmetal Alchemist',           
    'Hiromu Arakawa',          
    'Adventure, Dark Fantasy, Steampunk',          
    'The practice of alchemy shattered the physical forms of the Elric siblings. However, their unbreakable bond may hold the key to their restoration.
	In this realm, those who delve into the study and execution of alchemical transmutation are known as alchemists. These individuals abide by the Law of Equivalent Exchange, which mandates that something of equal value must be sacrificed in order to obtain something else.
	During an alchemical ceremony gone awry, Edward Elric lost both his arm and his leg, while his younger brother Alphonse was reduced to nothing but a sentient suit of armor. With the aid of automail prosthetics, Edward assumes the mantle of a state alchemist in the pursuit of the only means of reclaiming their physical bodies: the elusive Philosopher’s Stone.',          
    '2001-07-12',        
    '',           
    NULL          
);

INSERT INTO manga (
    title,
    author,
    genre,
    synopsis,
    publish_Date,
    cover_image,
    rating
)
VALUES (       
    'Hunter x Hunter',           
    'Yoshihiro Togashi',          
    'Adventure, Fantasy, Martial Arts',          
    '"Undiscovered riches, hidden caches of treasure... uncharted territories, mystical lands... "The enigmatic unknown." These words hold a tantalizing allure for those who are spellbound by their charm, known simply as "Hunters"!
	Gon Freecss longs to follow in the footsteps of his father, a man who abandoned him to pursue a life of adventure. But the path to becoming a Hunter is fraught with obstacles - only one in every hundred thousand can pass the grueling Hunter Exam. And thats just the first challenge on his quest. During the Exam, Gon seeks out the companionship of other aspiring Hunters - among them, the enigmatic Killua, the vengeful Kurapika, and the aspiring doctor, Leorio.
	Its a journey filled with adventure and danger, but for those who are willing to embrace it, the rewards are immeasurable - for they can emerge as the greatest Hunters the world has ever seen!"',          
    '1998-03-03',        
    '',           
    NULL          
);

INSERT INTO manga (
    title,
    author,
    genre,
    synopsis,
    publish_Date,
    cover_image,
    rating
)
VALUES (       
    '20th Centur Boys',           
    'Naoki Urasawa',          
    'Mystery, Science Fiction, Thriller',          
    'As the 20th century nears its end, a shared concern among people worldwide is that the world is evolving in an unfavorable way.
	Kenji Endo, a mild-mannered manager of a convenience store, faces financial difficulties while grappling with the sudden suicide of his old friend "Donkey" and the growing notoriety of a new cult led by a mysterious figure called "Friend." Kenji becomes increasingly uneasy until he discovers a few clues left behind by the deceased Donkey that reveal the cults true danger. Not only does the cult have a direct interest in Kenji and his childhood friends, but its ultimate goal threatens the entire world, and only Kenji and his friends can prevent it.
	As Kenji becomes involved in a perilous and intricate web of intrigue, he reunites with his childhood companions to uncover the truth connecting their past to the cults malevolent plan. Failure to succeed could bring devastating consequences, as the turn of the century approaches and the stakes are high - the end of the world.',          
    '1999-09-27',        
    '',           
    NULL          
);

INSERT INTO manga (
    title,
    author,
    genre,
    synopsis,
    publish_Date,
    cover_image,
    rating
)
VALUES (       
    'Monster',           
    'Naoki Urasawa',          
    'Crime, Mystery, Psychological Thriller',          
    'Kenzou Tenma, a renowned Japanese neurosurgeon working in post-war Germany, faces a difficult choice: to operate on Johan Liebert, an orphan boy on the verge of death, or on the mayor of Düsseldorf. In the end, Tenma decides to gamble his reputation by saving Johan, effectively leaving the mayor for dead.
	As a consequence of his actions, hospital director Heinemann strips Tenma of his position, and Heinemanns daughter Eva breaks off their engagement. Disgraced and shunned by his colleagues, Tenma loses all hope of a successful career—that is, until the mysterious killing of Heinemann gives him another chance.
Nine years later, Tenma is the head of the surgical department and close to becoming the director himself. Although all seems well for him at first, he soon becomes entangled in a chain of gruesome murders that have taken place throughout Germany. The culprit is a monster—the same one that Tenma saved on that fateful day nine years ago.',          
    '1994-12-05',        
    '',           
    NULL          
);

INSERT INTO manga (
    title,
    author,
    genre,
    synopsis,
    publish_Date,
    cover_image,
    rating
)
VALUES (       
    'Haikyu!!',           
    'Haruichi Furudate',          
    'Comedy, Coming-of-age, Sports',          
    'The sound of the whistle fills the gymnasium as the ball goes up in the air. A dig, a set, and finally a spike - the familiar sequence of moves in the game of volleyball. Two teams stand on opposite sides of the net, ready to battle it out.
	Despite his small stature of only 170 cm, Shouyou Hinata is inspired by the legendary "Little Giant" who overcame the towering wall of blockers. Determined to follow in his footsteps, Hinata forms a team in his final year of junior high and enters his first volleyball tournament. But his dreams are shattered when his team is crushed by the powerhouse Kitagawa Daiichi, led by the tyrannical "King of the Court" setter, Tobio Kageyama.
	Hinata seeks revenge against Kageyama and wants to prove himself in the high school volleyball world. But his plans are ruined when he discovers Kageyama on his new team at Karasuno High School.
	Now, Hinata must work together with Kageyama to overcome their differences and fulfill their shared goal of reaching the top of high school volleyball. Can they do it?',          
    '2012-02-20',        
    '',           
    NULL          
);

INSERT INTO manga (
    title,
    author,
    genre,
    synopsis,
    publish_Date,
    cover_image,
    rating
)
VALUES (       
    'Black Clover',           
    'Yuuki Tabata',          
    'Action, Comedy, Fantasy',          
    'Asta, a boisterous orphan with no magical abilities, yearns to become the Wizard King of the Clover Kingdom, a title reserved for the most powerful mage. His childhood friend and rival, Yuno, possesses the coveted wind magic and shares Astas ambition. Despite the stark contrast in their abilities, Asta tirelessly trains, hoping to awaken his latent magical powers and keep pace with Yuno.
	When a person comes of age at 15 in the Clover Kingdom, they receive a Grimoire that unlocks their magics full potential. At the ceremony, Yuno is gifted with a rare, four-leaf clover Grimoire symbolizing his strength, while Asta watches in vain for his own. Disheartened but unwavering, Asta witnesses Yunos Grimoire being stolen by a powerful mage. Despite being outmatched, Astas unrelenting spirit grants him a Grimoire of his own, an unprecedented black five-leaf clover.',          
    '2015-02-15',        
    '',           
    NULL          
);

INSERT INTO manga (
    title,
    author,
    genre,
    synopsis,
    publish_Date,
    cover_image,
    rating
)
VALUES (       
    'Dr. STONE',           
    'Boichi',          
    'Action, Comedy, Science Fiction',          
    'An enigmatic beam of light left humanity paralyzed and turned them to stone, leaving the planet desolate for centuries. However, greenery now dominates the landscape with sprawling forests and cities. Taiju Ooki is reanimated from stasis and reunites with his friend Senkuu, who seeks to investigate the root cause of the anomaly and restore the planets former splendor. While Taiju wants to save his lover, Senkuu is focused on the bigger picture.
They awaken Tsukasa Shishiou, a powerful figure, to help unravel the mysteries surrounding them. But they soon discover Tsukasa has his own motives. He sees the situation as a chance to rid the world of the chaos caused by modern technology and start anew. However, this clashes with Senkuus dedication to science, leading to an irreconcilable conflict between the two.',          
    '2017-03-06',        
    '',           
    NULL          
);

INSERT INTO manga (
    title,
    author,
    genre,
    synopsis,
    publish_Date,
    cover_image,
    rating
)
VALUES (       
    'Blue Lock',           
    'Muneyuki Kaneshiro',          
    'Action, Drama, Sports',          
    'In a bid to improve their soccer standings, the Japanese Football Association contracts the mysterious coach Jinpachi Ego to assist them in winning the World Cup. Jinpachi introduces the controversial Blue Lock program, which rounds up 300 talented high school strikers and pits them against each other. The ultimate prize is the coveted position of the national teams striker, but only the last player standing can claim it - failure means never joining the team.
Yoichi Isagi, a striker who failed at securing a win for his high school team in the national tournament, is called to take part in the high-risk Blue Lock project. Puzzled by the impact of his selflessness on his ability to score, Yoichi questions his team play strategy. However, with Blue Lock serving as his ultimate chance to chase his dreams and lead Japan to World Cup greatness as the worlds best striker, he focuses on perfecting his skills to win the grueling competition.',          
    '2018-07-31',        
    '',           
    NULL          
);

INSERT INTO manga (
    title,
    author,
    genre,
    synopsis,
    publish_Date,
    cover_image,
    rating
)
VALUES (       
    'Kagurabachi',           
    'Takeru Hokazono',          
    'Action, Drama, Supernatural',          
    'A former swordsmith apprentice embarks on a bloodthirsty path against a gang of sorcerers who have taken over the city!',          
    '2023-09-17',        
    '',           
    NULL          
);

INSERT INTO manga (
    title,
    author,
    genre,
    synopsis,
    publish_Date,
    cover_image,
    rating
)
VALUES (       
    'Slam Dunk',           
    'Takehiko Inoue',          
    'Comedy, Coming-of-age, Sports',          
    'Hanamichi Sakuragi, a tall, boisterous teenager with flame-red hair and physical strength beyond his years, is eager to put an end to his rejection streak of 50 and finally score a girlfriend as he begins his first year of Shohoku High. However, his reputation for delinquency and destructiveness precedes him, and most of his fellow students subsequently avoid him like the plague. As his first day of school ends, he is left with two strong thoughts: "I hate basketball" and "I need a girlfriend."
	Haruko Akagi, ignorant of Hanamichis history of misbehavior, notices his immense height and unwittingly approaches him, asking whether or not he likes basketball. Overcome by the fact that a girl is speaking to him, the red-haired giant blurts out a yes despite his true feelings. At the gym, Haruko asks if he can do a slam dunk. Though a complete novice, Hanamachi palms the ball and makes the leap...but overshoots, slamming his head into the backboard. Amazed by his near-inhuman physical abilities, Haruko quickly notifies the schools basketball captain of his feat. With this, Hanamichi is unexpectedly thrust into a world of competition for a girl he barely knows, but he soon discovers that there is perhaps more to basketball than he once thought.',          
    '1990-09-18',        
    '',           
    NULL          
);

INSERT INTO manga (
    title,
    author,
    genre,
    synopsis,
    publish_Date,
    cover_image,
    rating
)
VALUES (       
    'Demon Slayer',           
    'Koyoharu Gotouge',          
    'Action, Drama, Fantasy',          
    'Living with his impoverished family on a remote mountain, Tanjirou Kamado took on the responsibility of supporting them after his fathers death as the eldest sibling. One cold winter day, he ventured to the local village to sell some charcoal, only to be warned by a curious man about malevolent demons that roamed the night, thirsting for human flesh. As the sun began to set, Tanjirou was forced to stay the night in the mans home.
When he returned home the following day, Tanjirou was greeted with his worst fears realized. His entire family had been mercilessly slaughtered, leaving only his sister Nezuko behind, who had been transformed into a flesh-eating demon. Driven by a deep-seated loathing and despair, Tanjirou set out on a quest to avenge his family and save his cherished sister by finding a way to turn her back into a human and prevent her from harming others.',          
    '2016-02-14',        
    '',           
    NULL          
);