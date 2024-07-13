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
	status VARCHAR(50) DEFAULT NULL,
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

INSERT INTO volume (
    manga_id,
    title,
    author,
    genre,
    synopsis,
    status,
    cover_image,
    rating
)
VALUES (
    100,
    'One Piece Vol. 1: Romance Dawn',
    'Eiichiro Oda',
    'Adventure, Fantasy, Action',
    '"As a child, Monkey D. Luffy was inspired to become a pirate by listening to the tales of the buccaneer "Red-Haired" Shanks. But his life changed when Luffy accidentally ate the Gum-Gum Devil Fruit and gained the power to stretch like rubber ... at the cost of never being able to swim again! Years later, still vowing to become the king of the pirates, Luffy sets out on his adventure ... one guy alone in a rowboat, in search of the legendary "One Piece," said to be the greatest treasure in the world ..."',
    NULL,
    '.jpg',
    NULL
);

INSERT INTO volume (
    manga_id,
    title,
    author,
    genre,
    synopsis,
    status,
    cover_image,
    rating
)
VALUES (
    100,
    'One Piece Vol. 2: Buggy the Clown',
    'Eiichiro Oda',
    'Adventure, Fantasy, Action',
    'As a kid, Monkey D. Luffy vowed to become King of the Pirates and find the legendary treasure called the "One Piece." The enchanted Gum-Gum Fruit has given Luffy the power to stretch like rubber--and his new crewmate, the infamous pirate hunter Roronoa Zolo, strikes fear into the hearts of other buccaneers! But what chance does one rubber guy stand against Nami, a thief so tough she specializes in robbing pirates...or Captain Buggy, a fiendish pirate lord whose weird, clownish appearance conceals even weirder powers? Its pirate vs. pirate in the second swashbuckling volume of One Piece!',
    NULL,
    '.jpg',
    NULL
);

INSERT INTO volume (
    manga_id,
    title,
    author,
    genre,
    synopsis,
    status,
    cover_image,
    rating
)
VALUES (
    100,
    'One Piece Vol. 3: Volume 3',
    'Eiichiro Oda',
    'Adventure, Fantasy, Action',
    'Join Monkey D. Luffy and his swashbuckling crew in their search for the ultimate treasure, One Piece!
	
	As a child, Monkey D. Luffy dreamed of becoming King of the Pirates. But his life changed when he accidentally gained the power to stretch like rubber…at the cost of never being able to swim again! Years, later, Luffy sets off in search of the “One Piece,” said to be the greatest treasure in the world...
	
	Sure, lots of people say they want to be the King of the Pirates, but how many have the guts to do what it takes? When Monkey D. Luffy first set out to sea in a leaky rowboat, he had no idea what might lie over the horizon. Now he''s got a crew sort ofin the form of swordsman Roronoa Zolo and treasure-hunting thief Nami. If he wants to prove himself on the high seas, L...',
    NULL,
    '.jpg',
    NULL
);

INSERT INTO volume (
    manga_id,
    title,
    author,
    genre,
    synopsis,
    status,
    cover_image,
    rating
)
VALUES (
    100,
    'One Piece Vol. 4: The Black Cat Pirates',
    'Eiichiro Oda',
    'Adventure, Fantasy, Action',
    'Captain Kuro of the Black Cat Pirates was the most feared evil genius on the high seas...until he vanished. Most people believe he''s dead, but only his crew knows the truth: Captain Kuro has been lying low in a small seaside village, posing as a mild-mannered butler until the time for pillage is just right. Now that time has come, and the ruthless Black Cat Pirates are about to attack...
	
	Unless, of course, Monkey D.Luffy can stop them! All Luffy has on his side are his sword-wielding first mate, Zolo; his thieving navigator, Nami; Usopp, a local kid with a knack for telling lies; and his own bizarre rubber-limbed powers. If these four amateur pirates want to stop the entire Black Cat crew, they''ll have to come up with a pretty slick plan...',
    NULL,
    '.jpg',
    NULL
);

INSERT INTO volume (
    manga_id,
    title,
    author,
    genre,
    synopsis,
    status,
    cover_image,
    rating
)
VALUES (
    100,
    'One Piece Vol. 5: For Whom The Bell Tolls',
    'Eiichiro Oda',
    'Adventure, Fantasy, Action',
    'Once upon a time, Usopp was just a local boy with a talent for tall tales. Everyone in his little seaside village knew him as the joker who claimed to be a pirate captain and woke people up in the mornings by shouting "Pirates are coming!" But then real pirates landed on the beach...

	Now Usopp''s village is under attack by the Black Cat Pirates, one of the most legendary and feared crews on the high seas. And three young would-be pirates have joined him in defending the village: Nami the thief, Zolo the swordsman, and Luffy, the straw-hatted wannabe pirate with incredible rubber powers. Usopp is about to find out how an imaginary pirate stands up to the real thing... and what it means to be a real pirate. His neighbors would never believe it in a million years...',
    NULL,
    '.jpg',
    NULL
);

INSERT INTO volume (
    manga_id,
    title,
    author,
    genre,
    synopsis,
    status,
    cover_image,
    rating
)
VALUES (
    100,
    'One Piece Vol. 6: The Oath',
    'Eiichiro Oda',
    'Adventure, Fantasy, Action',
    'Luffy''s pirates thought they were just stopping in for a quick bite...but now Luffy''s been made a busboy on Baratie, the oceangoing restaurant, and it turns out some of the worst-mannered pirates on the Grand Line are just dying for a meal.

	Always one to look on the bright side, Luffy sets his sights on Sanji, the smart-talking, skirt-chasing assistant chef on the Baratie, as the Merry Go''s new cook. But it''ll take more than a vicious pirate battle and a little sweet talking from Nami to convince him to leave the Baratie and join Luffy''s team. His oath to feed any and all pirates in need keeps getting in the way. The question is: what do you do when the very same pirates you just fed now want to serve you up for dinner?',
    NULL,
    '.jpg',
    NULL
);

INSERT INTO volume (
    manga_id,
    title,
    author,
    genre,
    synopsis,
    status,
    cover_image,
    rating
)
VALUES (
    100,
    'One Piece Vol. 7: The Crap-Geezer',
    'Eiichiro Oda',
    'Adventure, Fantasy, Action',
    'Don Krieg''s evil pirate armada attempts to hijack the oceangoing restaurant Baratie, but the pirate cooks put up a fierce resistance until Krieg reveals one of the greatest secret weapons in his arsenal Invincible Pearl! When sous chef Sanji steps into the fray, it turns out that he and Chef Zeff have some unfinished business concerning the loss of the latter''s leg! Will their differences come between them or make the Baratie stronger? Either way, unfortunately for Luffy, it turns out that Don Krieg harbors an even deadlier weapon--Gin, the very man whose life Sanji once saved with a square meal!',
    NULL,
    '.jpg',
    NULL
);

INSERT INTO volume (
    manga_id,
    title,
    author,
    genre,
    synopsis,
    status,
    cover_image,
    rating
)
VALUES (
    100,
    'One Piece Vol. 8: I Won''t Die',
    'Eiichiro Oda',
    'Adventure, Fantasy, Action',
    'If Luffy wants to get out of a year''s worth of chore-boy duty on the oceangoing restaurant Baratie, he''s got to rid the seas of the evil Don Krieg. Unfortunately, Krieg''s armed to the teeth and aided by his "Demon Man," Commander Gin. The battle takes a surprising turn as Krieg reveals his increasingly deadly military might! Meanwhile, Nami has sailed off on the Merry Go with treasure in tow, and she''s headed to Arlong Park, home of creepy Captain Arlong and his Fish-Man Pirates. What business does Nami have at Arlong Park, anyway? Something fishy is going on and Luffy''s crew just may be in over their heads!',
    NULL,
    '.jpg',
    NULL
);

INSERT INTO volume (
    manga_id,
    title,
    author,
    genre,
    synopsis,
    status,
    cover_image,
    rating
)
VALUES (
    100,
    'One Piece Vol. 9: Tears',
    'Eiichiro Oda',
    'Adventure, Fantasy, Action',
    'As a child, Monkey D. Luffy dreamed of becoming King of the Pirates. But his life changed when he accidentally gained the power to stretch like rubber…at the cost of never being able to swim again! Years, later, Luffy sets off in search of the "One Piece," said to be the greatest treasure in the world...',
    NULL,
    '.jpg',
    NULL
);

INSERT INTO volume (
    manga_id,
    title,
    author,
    genre,
    synopsis,
    status,
    cover_image,
    rating
)
VALUES (
    100,
    'One Piece Vol. 10: OK, Let''s Stand Up!',
    'Eiichiro Oda',
    'Adventure, Fantasy, Action',
    'As a child, Monkey D. Luffy dreamed of becoming King of the Pirates. But his life changed when he accidentally gained the power to stretch like rubber…at the cost of never being able to swim again! Years, later, Luffy sets off in search of the "One Piece," said to be the greatest treasure in the world...',
    NULL,
    '.jpg',
    NULL
);

INSERT INTO volume (
    manga_id,
    title,
    author,
    genre,
    synopsis,
    status,
    cover_image,
    rating
)
VALUES (
    100,
    'One Piece Vol. 11: The Meanest Man in the East',
    'Eiichiro Oda',
    'Adventure, Fantasy, Action',
    'As a child, Monkey D. Luffy dreamed of becoming King of the Pirates. But his life changed when he accidentally gained the power to stretch like rubber…at the cost of never being able to swim again! Years, later, Luffy sets off in search of the "One Piece," said to be the greatest treasure in the world...',
    NULL,
    '.jpg',
    NULL
);

INSERT INTO volume (
    manga_id,
    title,
    author,
    genre,
    synopsis,
    status,
    cover_image,
    rating
)
VALUES (
    100,
    'One Piece Vol. 12: The Legend Begins',
    'Eiichiro Oda',
    'Adventure, Fantasy, Action',
    'When Monkey D. Luffy accidentally gains the power to stretch like rubber at the cost of never being able to swim again, he and his crew of pirate wannabes set off in search of the "One Piece," the greatest treasure in the world.',
    NULL,
    '.jpg',
    NULL
);

INSERT INTO volume (
    manga_id,
    title,
    author,
    genre,
    synopsis,
    status,
    cover_image,
    rating
)
VALUES (
    100,
    'One Piece Vol. 13: It''s All Right!',
    'Eiichiro Oda',
    'Adventure, Fantasy, Action',
    'As a child, Monkey D. Luffy dreamed of becoming King of the Pirates. But his life changed when he accidentally gained the power to stretch like rubber…at the cost of never being able to swim again! Years, later, Luffy sets off in search of the "One Piece," said to be the greatest treasure in the world...',
    NULL,
    '.jpg',
    NULL
);

INSERT INTO volume (
    manga_id,
    title,
    author,
    genre,
    synopsis,
    status,
    cover_image,
    rating
)
VALUES (
    100,
    'One Piece Vol. 14: Instinct',
    'Eiichiro Oda',
    'Adventure, Fantasy, Action',
    'As a child, Monkey D. Luffy dreamed of becoming King of the Pirates. But his life changed when he accidentally gained the power to stretch like rubber…at the cost of never being able to swim again! Years, later, Luffy sets off in search of the "One Piece," said to be the greatest treasure in the world...',
    NULL,
    '.jpg',
    NULL
);

INSERT INTO volume (
    manga_id,
    title,
    author,
    genre,
    synopsis,
    status,
    cover_image,
    rating
)
VALUES (
    100,
    'One Piece Vol. 15: Straight Ahead!!!',
    'Eiichiro Oda',
    'Adventure, Fantasy, Action',
    'Nami''s sick! Now the Merry Go is without her navigator! Luffy and crew have but one choice find land and hopefully a doctor. They miraculously stumble upon Drum Island, where it is eternally winter, but upon arriving they find out the island has only one medical professional--and she''s a witch! With Nami''s life on the line, Luffy sets out through the snow-laden fields to find this doctor, witch or not!',
    NULL,
    '.jpg',
    NULL
);

INSERT INTO volume (
    manga_id,
    title,
    author,
    genre,
    synopsis,
    status,
    cover_image,
    rating
)
VALUES (
    100,
    'One Piece Vol. 16: Carrying on His Will',
    'Eiichiro Oda',
    'Adventure, Fantasy, Action',
    'Avalanche! Luffy and Sanji surf a tree down a mountain on a fast-moving wave of snow and just avoid being buried alive. But then the demented King Wapol suddenly appears and orders Luffy''s and Sanji''s deaths. With no time to lose, Luffy evades the attacks. Then, out of the blue, an unlikely friend comes to his rescue! A friend who was trying to kill him only hours before!',
    NULL,
    '.jpg',
    NULL
);

INSERT INTO volume (
    manga_id,
    title,
    author,
    genre,
    synopsis,
    status,
    cover_image,
    rating
)
VALUES (
    100,
    'One Piece Vol. 17: Hiriluk''s Cherry Blossoms',
    'Eiichiro Oda',
    'Adventure, Fantasy, Action',
    'It''s the final showdown with the metallic King Wapol! He wants his castle back and he''s not taking "no" for an answer. Well, Luffy, Sanji and their newfound friend Tony Tony Chopper aren''t giving up so easily! But our heroes have their hands full--especially with Wapol''s ability to modify his body depending on what he eats! Meanwhile, down the mountain in Big Horn village the people are devastated as their beloved leader lies in the snow, badly injured. But all is not lost when Wapol''s deadly 20 Doctors make an unbelievable announcement!',
    NULL,
    '.jpg',
    NULL
);

INSERT INTO volume (
    manga_id,
    title,
    author,
    genre,
    synopsis,
    status,
    cover_image,
    rating
)
VALUES (
    100,
    'One Piece Vol. 18: Ace Arrives',
    'Eiichiro Oda',
    'Adventure, Fantasy, Action',
    'The Straw Hats at long last reach Alabasta! But their stay is cut short when Luffy attracts too much attention from the Navy. They''re not the only ones interested in Luffy--someone from his past has been waiting for him too! Meanwhile, the Baroque Works'' agents are summoned together when their leader, the dastardly Mr. Zero, aka Sir Crocodile, learns that Luffy is still alive and orders his immediate extermination!',
    NULL,
    '.jpg',
    NULL
);

INSERT INTO volume (
    manga_id,
    title,
    author,
    genre,
    synopsis,
    status,
    cover_image,
    rating
)
VALUES (
    100,
    'One Piece Vol. 19: Rebellion',
    'Eiichiro Oda',
    'Adventure, Fantasy, Action',
    'Luffy and pals are headed for the fabled Rainbase, the town of dreams. There they accidentally attract the unwanted attention of the Baroque Works security as well as their old "pal" Captain Smoker! While beating a hasty retreat from both, Ms. All Sunday invites the crew to the casino''s VIP room, which turns out to be a trap. To make matters worse, Vivi gets separated from the others and is pursued by the Baroque Works! Will she be able to shake her pursuers and spring her friends?!',
    NULL,
    '.jpg',
    NULL
);

INSERT INTO volume (
    manga_id,
    title,
    author,
    genre,
    synopsis,
    status,
    cover_image,
    rating
)
VALUES (
    100,
    'One Piece Vol. 20: Showdown at Alubarna',
    'Eiichiro Oda',
    'Adventure, Fantasy, Action',
    'When leaving Rainbase to head off the rebels in the capital city of Alubarna, Luffy gets pulled aside by Crocodile for some cozy one-on-one time! With only three minutes to fight, can Luffy take on the sand pirate on his domain?! The rest of the crew must help Vivi stop the rebels, but the formidable Officer Agents have been waiting for them at the city gates! Will Vivi be in time to stop the inevitable clash between the rebels and the Army?!',
    NULL,
    '.jpg',
    NULL
);

INSERT INTO volume (
    manga_id,
    title,
    author,
    genre,
    synopsis,
    status,
    cover_image,
    rating
)
VALUES (
    100,
    'One Piece Vol. 21: Utopia',
    'Eiichiro Oda',
    'Adventure, Fantasy, Action',
    'The Straw Hats are keeping the Officer Agents preoccupied while Vivi makes her way to the palace. Sanji''s got his hands full with Mr. 2 Bon Clay while Zolo battles mano a mano with Mr. 1--or rather sword to sword body in this case! That leaves Nami on her own with Ms. Doublefinger--a prickly predicament with only her wits and Usopp''s special weapon to depend on. Can the Straw Hats prevail against the best of the Baroque Works?!',
    NULL,
    '.jpg',
    NULL
);

INSERT INTO volume (
    manga_id,
    title,
    author,
    genre,
    synopsis,
    status,
    cover_image,
    rating
)
VALUES (
    100,
    'One Piece Vol. 22: Hope!!',
    'Eiichiro Oda',
    'Adventure, Fantasy, Action',
    'When Crocodile''s evildoing is revealed, the rebellion that will destroy Alabasta just might be averted... But the Baroque Works will do everything in their power to make sure that doesn''t happen--even if they have to kill Princess Vivi! The Straw Hats will have the fight of their lives to keep this evil Croc from getting his way!',
    NULL,
    '.jpg',
    NULL
);

INSERT INTO volume (
    manga_id,
    title,
    author,
    genre,
    synopsis,
    status,
    cover_image,
    rating
)
VALUES (
    100,
    'One Piece Vol. 23: Vivi''s Adventure',
    'Eiichiro Oda',
    'Adventure, Fantasy, Action',
    'As a child, Monkey D. Luffy dreamed of becoming King of the Pirates. But his life changed when he accidentally gained the power to stretch like rubber…at the cost of never being able to swim again! Years, later, Luffy sets off in search of the "One Piece," said to be the greatest treasure in the world...',
    NULL,
    '.jpg',
    NULL
);

INSERT INTO volume (
    manga_id,
    title,
    author,
    genre,
    synopsis,
    status,
    cover_image,
    rating
)
VALUES (
    100,
    'One Piece Vol. 24: People''s Dreams',
    'Eiichiro Oda',
    'Adventure, Fantasy, Action',
    'As a child, Monkey D. Luffy dreamed of becoming King of the Pirates. But his life changed when he accidentally gained the power to stretch like rubber…at the cost of never being able to swim again! Years, later, Luffy sets off in search of the "One Piece," said to be the greatest treasure in the world...',
    NULL,
    '.jpg',
    NULL
);

INSERT INTO volume (
    manga_id,
    title,
    author,
    genre,
    synopsis,
    status,
    cover_image,
    rating
)
VALUES (
    100,
    'One Piece Vol. 25: The 100 Million Berry Man',
    'Eiichiro Oda',
    'Adventure, Fantasy, Action',
    'As a child, Monkey D. Luffy dreamed of becoming King of the Pirates. But his life changed when he accidentally gained the power to stretch like rubber…at the cost of never being able to swim again! Years, later, Luffy sets off in search of the "One Piece," said to be the greatest treasure in the world...',
    NULL,
    '.jpg',
    NULL
);

INSERT INTO volume (
    manga_id,
    title,
    author,
    genre,
    synopsis,
    status,
    cover_image,
    rating
)
VALUES (
    100,
    'One Piece Vol. 26: Adventure on Kami''s Island',
    'Eiichiro Oda',
    'Adventure, Fantasy, Action',
    'The Straw Hats have made it to the ocean in the sky, but not everything is as angelic as they had imagined. Charged with illegal entry, they are being pursued by not only the Skypiea Police, but all the other inhabitants of the sky too! Everyone wants them out, but will these outlaws be allowed to leave in peace?!',
    NULL,
    '.jpg',
    NULL
);

INSERT INTO volume (
    manga_id,
    title,
    author,
    genre,
    synopsis,
    status,
    cover_image,
    rating
)
VALUES (
    100,
    'One Piece Vol. 27: Overture',
    'Eiichiro Oda',
    'Adventure, Fantasy, Action',
    'As a child, Monkey D. Luffy dreamed of becoming King of the Pirates. But his life changed when he accidentally gained the power to stretch like rubber…at the cost of never being able to swim again! Years, later, Luffy sets off in search of the "One Piece," said to be the greatest treasure in the world...',
    NULL,
    '.jpg',
    NULL
);

INSERT INTO volume (
    manga_id,
    title,
    author,
    genre,
    synopsis,
    status,
    cover_image,
    rating
)
VALUES (
    100,
    'One Piece Vol. 28: Wyper the Berserker',
    'Eiichiro Oda',
    'Adventure, Fantasy, Action',
    'The Straw Hat pirates embark on a plan to become superrich. They just have to find the hidden treasure in El Dorado, the lost city of gold, and then make a getaway on their ship. But unknown terrors lurk around every corner of this island paradise known as Skypiea, including a tyrant named Eneru who enjoys making a game of death!',
    NULL,
    '.jpg',
    NULL
);

INSERT INTO volume (
    manga_id,
    title,
    author,
    genre,
    synopsis,
    status,
    cover_image,
    rating
)
VALUES (
    100,
    'One Piece Vol. 29: Oratorio',
    'Eiichiro Oda',
    'Adventure, Fantasy, Action',
    'As a child, Monkey D. Luffy dreamed of becoming King of the Pirates. But his life changed when he accidentally gained the power to stretch like rubber…at the cost of never being able to swim again! Years, later, Luffy sets off in search of the "One Piece," said to be the greatest treasure in the world...',
    NULL,
    '.jpg',
    NULL
);

INSERT INTO volume (
    manga_id,
    title,
    author,
    genre,
    synopsis,
    status,
    cover_image,
    rating
)
VALUES (
    100,
    'One Piece Vol. 30: Capriccio',
    'Eiichiro Oda',
    'Adventure, Fantasy, Action',
    'As Kami Eneru plans to obliterate Skypiea with all his unsuspecting followers on it, Nami can only stand by as he wipes out the Straw Hats. Switching allegiances in order to survive, all she can do is hope for a savior. Could the best defense against a deadly lightning bolt from above be a certain rubbery pirate?!',
    NULL,
    '.jpg',
    NULL
);

INSERT INTO volume (
    manga_id,
    title,
    author,
    genre,
    synopsis,
    status,
    cover_image,
    rating
)
VALUES (
    100,
    'One Piece Vol. 31: We''ll Be Here',
    'Eiichiro Oda',
    'Adventure, Fantasy, Action',
    'As a child, Monkey D. Luffy dreamed of becoming King of the Pirates. But his life changed when he accidentally gained the power to stretch like rubber…at the cost of never being able to swim again! Years, later, Luffy sets off in search of the "One Piece," said to be the greatest treasure in the world...',
    NULL,
    '.jpg',
    NULL
);

INSERT INTO volume (
    manga_id,
    title,
    author,
    genre,
    synopsis,
    status,
    cover_image,
    rating
)
VALUES (
    100,
    'One Piece Vol. 32: Love Song',
    'Eiichiro Oda',
    'Adventure, Fantasy, Action',
    'As a child, Monkey D. Luffy dreamed of becoming King of the Pirates. But his life changed when he accidentally gained the power to stretch like rubber…at the cost of never being able to swim again! Years, later, Luffy sets off in search of the "One Piece," said to be the greatest treasure in the world...',
    NULL,
    '.jpg',
    NULL
);

INSERT INTO volume (
    manga_id,
    title,
    author,
    genre,
    synopsis,
    status,
    cover_image,
    rating
)
VALUES (
    100,
    'One Piece Vol. 33: Davy Back Fight!!',
    'Eiichiro Oda',
    'Adventure, Fantasy, Action',
    'As a child, Monkey D. Luffy dreamed of becoming King of the Pirates. But his life changed when he accidentally gained the power to stretch like rubber…at the cost of never being able to swim again! Years, later, Luffy sets off in search of the "One Piece," said to be the greatest treasure in the world...',
    NULL,
    '.jpg',
    NULL
);

INSERT INTO volume (
    manga_id,
    title,
    author,
    genre,
    synopsis,
    status,
    cover_image,
    rating
)
VALUES (
    100,
    'One Piece Vol. 34: The City of Water, Water Seven',
    'Eiichiro Oda',
    'Adventure, Fantasy, Action',
    'As a child, Monkey D. Luffy dreamed of becoming King of the Pirates. But his life changed when he accidentally gained the power to stretch like rubber…at the cost of never being able to swim again! Years, later, Luffy sets off in search of the "One Piece," said to be the greatest treasure in the world...',
    NULL,
    '.jpg',
    NULL
);

INSERT INTO volume (
    manga_id,
    title,
    author,
    genre,
    synopsis,
    status,
    cover_image,
    rating
)
VALUES (
    100,
    'One Piece Vol. 35: Captain',
    'Eiichiro Oda',
    'Adventure, Fantasy, Action',
    'As a child, Monkey D. Luffy dreamed of becoming King of the Pirates. But his life changed when he accidentally gained the power to stretch like rubber…at the cost of never being able to swim again! Years, later, Luffy sets off in search of the "One Piece," said to be the greatest treasure in the world...',
    NULL,
    '.jpg',
    NULL
);

INSERT INTO volume (
    manga_id,
    title,
    author,
    genre,
    synopsis,
    status,
    cover_image,
    rating
)
VALUES (
    100,
    'One Piece Vol. 36: The Ninth Justice',
    'Eiichiro Oda',
    'Adventure, Fantasy, Action',
    '',
    NULL,
    '.jpg',
    NULL
);

INSERT INTO volume (
    manga_id,
    title,
    author,
    genre,
    synopsis,
    status,
    cover_image,
    rating
)
VALUES (
    100,
    'One Piece Vol. 37: Tom',
    'Eiichiro Oda',
    'Adventure, Fantasy, Action',
    'As the true identities of the CP9 assassins are revealed, so is their real motive--to get their hands on the blueprints for the Pluton, the most destructive weapon of the ancient world! With Robin leaving the crew of her own free will, the CP9 won''t let anything stand in the way of their mission... least of all the Straw Hats!',
    NULL,
    '.jpg',
    NULL
);

INSERT INTO volume (
    manga_id,
    title,
    author,
    genre,
    synopsis,
    status,
    cover_image,
    rating
)
VALUES (
    100,
    'One Piece Vol. 38: Rocketman!!',
    'Eiichiro Oda',
    'Adventure, Fantasy, Action',
    'After finding out the real reason for Robin''s betrayal, the Straw Hats are in a madcap race to rescue her from CP9, the Navy''s elite assassin group. But first they''ll have to find a way to sail through the tidal wave known as Aqua Laguna. Will the Rocketman be seaworthy for the task at hand, or will it be a runaway train to catastrophe?!',
    NULL,
    '.jpg',
    NULL
);

INSERT INTO volume (
    manga_id,
    title,
    author,
    genre,
    synopsis,
    status,
    cover_image,
    rating
)
VALUES (
    100,
    'One Piece Vol. 39: Scramble',
    'Eiichiro Oda',
    'Adventure, Fantasy, Action',
    'As a child, Monkey D. Luffy dreamed of becoming King of the Pirates. But his life changed when he accidentally gained the power to stretch like rubber…at the cost of never being able to swim again! Years, later, Luffy sets off in search of the "One Piece," said to be the greatest treasure in the world...',
    NULL,
    '.jpg',
    NULL
);

INSERT INTO volume (
    manga_id,
    title,
    author,
    genre,
    synopsis,
    status,
    cover_image,
    rating
)
VALUES (
    100,
    'One Piece Vol. 40: Gear',
    'Eiichiro Oda',
    'Adventure, Fantasy, Action',
    'Hankering for a fight, Luffy''s got a jump start on the battle to rescue Robin and Franky before they''re sentenced by the Navy''s court at Enies Lobby. Now that the Straw Hats and the Franky Family have banded together, the World Government is in for an epic battle. But did the Navy deceive Robin into sacrificing herself in order to trap the Straw Hats?!',
    NULL,
    '.jpg',
    NULL
);

INSERT INTO volume (
    manga_id,
    title,
    author,
    genre,
    synopsis,
    status,
    cover_image,
    rating
)
VALUES (
    100,
    'One Piece Vol. 41: Declaration of War',
    'Eiichiro Oda',
    'Adventure, Fantasy, Action',
    'Robin and Franky have been captured by CP9 and locked in the courthouse on Enies Lobby. The Straw Hats and Franky''s crew must join forces if they want to save their friends. But before they can rescue them, they must face Spandam''s six deadly assassins. Can the two groups work together, or will CP9 finally win?',
    NULL,
    '.jpg',
    NULL
);

INSERT INTO volume (
    manga_id,
    title,
    author,
    genre,
    synopsis,
    status,
    cover_image,
    rating
)
VALUES (
    100,
    'One Piece Vol. 42: Pirates Vs. CP9',
    'Eiichiro Oda',
    'Adventure, Fantasy, Action',
    'As a child, Monkey D. Luffy dreamed of becoming King of the Pirates. But his life changed when he accidentally gained the power to stretch like rubber…at the cost of never being able to swim again! Years, later, Luffy sets off in search of the "One Piece," said to be the greatest treasure in the world...',
    NULL,
    '.jpg',
    NULL
);

INSERT INTO volume (
    manga_id,
    title,
    author,
    genre,
    synopsis,
    status,
    cover_image,
    rating
)
VALUES (
    100,
    'One Piece Vol. 43: Legend of a Hero',
    'Eiichiro Oda',
    'Adventure, Fantasy, Action',
    'As a child, Monkey D. Luffy dreamed of becoming King of the Pirates. But his life changed when he accidentally gained the power to stretch like rubber…at the cost of never being able to swim again! Years, later, Luffy sets off in search of the "One Piece," said to be the greatest treasure in the world...',
    NULL,
    '.jpg',
    NULL
);

INSERT INTO volume (
    manga_id,
    title,
    author,
    genre,
    synopsis,
    status,
    cover_image,
    rating
)
VALUES (
    100,
    'One Piece Vol. 44: Let''s Go Back',
    'Eiichiro Oda',
    'Adventure, Fantasy, Action',
    'The battle between Luffy and CP9 agent Rob Lucci escalates while the rest of the crew tries to escape to safety through the Gates of Justice. Suddenly, a fleet of warships sent by the Navy Headquarters arrives on the scene and begins bombarding the island. Will the crew get away before the island is blown to smithereens?!',
    NULL,
    '.jpg',
    NULL
);

INSERT INTO volume (
    manga_id,
    title,
    author,
    genre,
    synopsis,
    status,
    cover_image,
    rating
)
VALUES (
    100,
    'One Piece Vol. 45: You Have My Sympathies',
    'Eiichiro Oda',
    'Adventure, Fantasy, Action',
    'Without a ship to sail, the Straw Hats are grounded for good. Luckily, the inhabitants of Water Seven rally together to help them out to show their appreciation. But the crew will need to set sail quickly when Vice Admiral Garp comes after them. Luffy knows all too well that he won''t stand a chance if this fearsome Navy officer catches him!',
    NULL,
    '.jpg',
    NULL
);

INSERT INTO volume (
    manga_id,
    title,
    author,
    genre,
    synopsis,
    status,
    cover_image,
    rating
)
VALUES (
    100,
    'One Piece Vol. 46: Adventure on Ghost Island',
    'Eiichiro Oda',
    'Adventure, Fantasy, Action',
    'When the Straw Hats encounter a mysterious barrel on the open sea, little do they know that it''s a trap. Losing control of their ship, they''re steered toward Thriller Bark. Any rational sailor would think twice before going ashore on an island full of zombies. But with Luffy at the helm, the Straw Hats are in for a scare as they become the targets of the dreaded Gecko Moria!',
    NULL,
    '.jpg',
    NULL
);

INSERT INTO volume (
    manga_id,
    title,
    author,
    genre,
    synopsis,
    status,
    cover_image,
    rating
)
VALUES (
    100,
    'One Piece Vol. 47: Cloudy, Partly Bony',
    'Eiichiro Oda',
    'Adventure, Fantasy, Action',
    'As a child, Monkey D. Luffy dreamed of becoming King of the Pirates. But his life changed when he accidentally gained the power to stretch like rubber…at the cost of never being able to swim again! Years, later, Luffy sets off in search of the "One Piece," said to be the greatest treasure in the world...',
    NULL,
    '.jpg',
    NULL
);

INSERT INTO volume (
    manga_id,
    title,
    author,
    genre,
    synopsis,
    status,
    cover_image,
    rating
)
VALUES (
    100,
    'One Piece Vol. 48: Adventures of Oars',
    'Eiichiro Oda',
    'Adventure, Fantasy, Action',
    'As a child, Monkey D. Luffy dreamed of becoming King of the Pirates. But his life changed when he accidentally gained the power to stretch like rubber…at the cost of never being able to swim again! Years, later, Luffy sets off in search of the "One Piece," said to be the greatest treasure in the world...',
    NULL,
    '.jpg',
    NULL
);

INSERT INTO volume (
    manga_id,
    title,
    author,
    genre,
    synopsis,
    status,
    cover_image,
    rating
)
VALUES (
    100,
    'One Piece Vol. 49: Nightmare Luffy',
    'Eiichiro Oda',
    'Adventure, Fantasy, Action',
    'In their effort to help their new friend Brook regain his shadow from Gecko Moria and his army of zombies, Luffy, Sanji and Zolo lose their shadows too! A human with no shadow will die if sunlight hits them! Can the crew defeat one of the Seven Warlords of the Sea to get their shadows back before the sun rises?',
    NULL,
    '.jpg',
    NULL
);

INSERT INTO volume (
    manga_id,
    title,
    author,
    genre,
    synopsis,
    status,
    cover_image,
    rating
)
VALUES (
    100,
    'One Piece Vol. 50: Arriving Again',
    'Eiichiro Oda',
    'Adventure, Fantasy, Action',
    'As a child, Monkey D. Luffy dreamed of becoming King of the Pirates. But his life changed when he accidentally gained the power to stretch like rubber…at the cost of never being able to swim again! Years, later, Luffy sets off in search of the "One Piece," said to be the greatest treasure in the world...',
    NULL,
    '.jpg',
    NULL
);

INSERT INTO volume (
    manga_id,
    title,
    author,
    genre,
    synopsis,
    status,
    cover_image,
    rating
)
VALUES (
    100,
    'One Piece Vol. 51: The Eleven Supernovas',
    'Eiichiro Oda',
    'Adventure, Fantasy, Action',
    'Camie the mermaid offers to take Luffy and the crew to Fish-Man Island if they''ll help rescue her boss Hachi from the notorious Flying Fish Riders. Ignoring all of the warning signs (hint: her boss sounds suspiciously like an old enemy!), the crew agrees to help their mermaid friend, only to end up losing Camie to other kidnappers!',
    NULL,
    '.jpg',
    NULL
);

INSERT INTO volume (
    manga_id,
    title,
    author,
    genre,
    synopsis,
    status,
    cover_image,
    rating
)
VALUES (
    100,
    'One Piece Vol. 52: Roger and Rayleigh',
    'Eiichiro Oda',
    'Adventure, Fantasy, Action',
    'In his effort to save Camie the mermaid from being sold to the highest bidder, Luffy''s attack on an exalted Celestial Dragon has given the Navy the green light to send the Admirals in after him. But the Straw Hats get help from an unexpected source--a mysterious outlaw who knows all about Gold Roger, the original King of the Pirates!',
    NULL,
    '.jpg',
    NULL
);

INSERT INTO volume (
    manga_id,
    title,
    author,
    genre,
    synopsis,
    status,
    cover_image,
    rating
)
VALUES (
    100,
    'One Piece Vol. 53: Natural Born King',
    'Eiichiro Oda',
    'Adventure, Fantasy, Action',
    'When the Straw Hats come in contact with Bartholomew Kuma''s bare paw, this Warlord of the Sea''s teleportation power sends them flying to an unknown location. Luffy lands on a maiden island where he battles the local Amazons. But with the crew scattered all around the world, will they ever be able to meet up again?!',
    NULL,
    '.jpg',
    NULL
);

INSERT INTO volume (
    manga_id,
    title,
    author,
    genre,
    synopsis,
    status,
    cover_image,
    rating
)
VALUES (
    100,
    'One Piece Vol. 54: Unstoppable',
    'Eiichiro Oda',
    'Adventure, Fantasy, Action',
    'With his brother Ace locked up in the Naval prison Impel Down, Luffy doesn''t have much time to rescue him before his imminent execution. While he may have found a way to sneak into the maximum-security prison, finding Ace isn''t going to be as easy. But a chance reunion with some former enemies just might be a blessing in disguise!',
    NULL,
    '.jpg',
    NULL
);

INSERT INTO volume (
    manga_id,
    title,
    author,
    genre,
    synopsis,
    status,
    cover_image,
    rating
)
VALUES (
    100,
    'One Piece Vol. 55: A Ray of Hope',
    'Eiichiro Oda',
    'Adventure, Fantasy, Action',
    'Luffy''s got some backup in his former enemies Buggy the Clown, Mr. 2 Bon Clay and Mr. 3 as he tries to rescue his brother from Impel Down prison. But now Warden Magellan, with his Venom-Venom powers, is out to stop him! Can Luffy survive such a dangerous attack from a person whose very breath is a deadly weapon, or could his ace in the hole possibly be a "queen"?',
    NULL,
    '.jpg',
    NULL
);

INSERT INTO volume (
    manga_id,
    title,
    author,
    genre,
    synopsis,
    status,
    cover_image,
    rating
)
VALUES (
    100,
    'One Piece Vol. 56: Thank You',
    'Eiichiro Oda',
    'Adventure, Fantasy, Action',
    'With Ivankov''s help, Luffy now struggles to make his way back out of Impel Down in order to prevent the execution of his brother Ace. All the prisoners will have to work together if they ever hope to get past the dangerous Warden Magellan. But will an earth-shattering proclamation by the World Government turn everything upside down?',
    NULL,
    '.jpg',
    NULL
);

INSERT INTO volume (
    manga_id,
    title,
    author,
    genre,
    synopsis,
    status,
    cover_image,
    rating
)
VALUES (
    100,
    'One Piece Vol. 57: Paramount War',
    'Eiichiro Oda',
    'Adventure, Fantasy, Action',
    'All-out war has broken out between the Whitebeard Pirates and the Navy. Whitebeard''s crew is said to be the most powerful in the New World, but they''ll have their hands full against the Navy Admirals and the remaining Warlords of the Sea. Meanwhile, can Luffy reach Navy headquarters in time to save his brother Ace?',
    NULL,
    '.jpg',
    NULL
);

INSERT INTO volume (
    manga_id,
    title,
    author,
    genre,
    synopsis,
    status,
    cover_image,
    rating
)
VALUES (
    100,
    'One Piece Vol. 58: The Name of This Era Is "Whitebeard"',
    'Eiichiro Oda',
    'Adventure, Fantasy, Action',
    'As a child, Monkey D. Luffy dreamed of becoming King of the Pirates. But his life changed when he accidentally gained the power to stretch like rubber…at the cost of never being able to swim again! Years, later, Luffy sets off in search of the "One Piece," said to be the greatest treasure in the world...',
    NULL,
    '.jpg',
    NULL
);

INSERT INTO volume (
    manga_id,
    title,
    author,
    genre,
    synopsis,
    status,
    cover_image,
    rating
)
VALUES (
    100,
    'One Piece Vol. 60: My Little Brother',
    'Eiichiro Oda',
    'Adventure, Fantasy, Action',
    'As a child, Monkey D. Luffy dreamed of becoming King of the Pirates. But his life changed when he accidentally gained the power to stretch like rubber…at the cost of never being able to swim again! Years, later, Luffy sets off in search of the "One Piece," said to be the greatest treasure in the world...',
    NULL,
    '.jpg',
    NULL
);

INSERT INTO volume (
    manga_id,
    title,
    author,
    genre,
    synopsis,
    status,
    cover_image,
    rating
)
VALUES (
    100,
    'One Piece Vol. 61: Romance Dawn for the New World',
    'Eiichiro Oda',
    'Adventure, Fantasy, Action',
    'As a child, Monkey D. Luffy dreamed of becoming King of the Pirates. But his life changed when he accidentally gained the power to stretch like rubber…at the cost of never being able to swim again! Years, later, Luffy sets off in search of the "One Piece," said to be the greatest treasure in the world...',
    NULL,
    '.jpg',
    NULL
);

INSERT INTO volume (
    manga_id,
    title,
    author,
    genre,
    synopsis,
    status,
    cover_image,
    rating
)
VALUES (
    100,
    'One Piece Vol. 62: Adventure on Fish-Man Island',
    'Eiichiro Oda',
    'Adventure, Fantasy, Action',
    'As a child, Monkey D. Luffy dreamed of becoming King of the Pirates. But his life changed when he accidentally gained the power to stretch like rubber…at the cost of never being able to swim again! Years, later, Luffy sets off in search of the "One Piece," said to be the greatest treasure in the world...',
    NULL,
    '.jpg',
    NULL
);

INSERT INTO volume (
    manga_id,
    title,
    author,
    genre,
    synopsis,
    status,
    cover_image,
    rating
)
VALUES (
    100,
    'One Piece Vol. 63: Otohime and Tiger',
    'Eiichiro Oda',
    'Adventure, Fantasy, Action',
    'As a child, Monkey D. Luffy dreamed of becoming King of the Pirates. But his life changed when he accidentally gained the power to stretch like rubber…at the cost of never being able to swim again! Years, later, Luffy sets off in search of the "One Piece," said to be the greatest treasure in the world...',
    NULL,
    '.jpg',
    NULL
);

INSERT INTO volume (
    manga_id,
    title,
    author,
    genre,
    synopsis,
    status,
    cover_image,
    rating
)
VALUES (
    100,
    'One Piece Vol. 64: 100,000 Vs. 10',
    'Eiichiro Oda',
    'Adventure, Fantasy, Action',
    'As a child, Monkey D. Luffy dreamed of becoming King of the Pirates. But his life changed when he accidentally gained the power to stretch like rubber…at the cost of never being able to swim again! Years, later, Luffy sets off in search of the "One Piece," said to be the greatest treasure in the world...',
    NULL,
    '.jpg',
    NULL
);

INSERT INTO volume (
    manga_id,
    title,
    author,
    genre,
    synopsis,
    status,
    cover_image,
    rating
)
VALUES (
    100,
    'One Piece Vol. 65: To Nothing',
    'Eiichiro Oda',
    'Adventure, Fantasy, Action',
    'The Straw Hat crew are the only ones standing in the way of the New Fish-Man pirates taking complete control over Fish-Man Island. And when Hody puts his diabolical plan into action, only Luffy can stop him. Luffy may have become much more powerful thanks to his training, but how can he hope to defeat a Fish-Man at the bottom of the ocean?!',
    NULL,
    '.jpg',
    NULL
);

INSERT INTO volume (
    manga_id,
    title,
    author,
    genre,
    synopsis,
    status,
    cover_image,
    rating
)
VALUES (
    100,
    'One Piece Vol. 66: The Road Toward The Sun',
    'Eiichiro Oda',
    'Adventure, Fantasy, Action',
    'As a child, Monkey D. Luffy dreamed of becoming King of the Pirates. But his life changed when he accidentally gained the power to stretch like rubber…at the cost of never being able to swim again! Years, later, Luffy sets off in search of the "One Piece," said to be the greatest treasure in the world...',
    NULL,
    '.jpg',
    NULL
);

INSERT INTO volume (
    manga_id,
    title,
    author,
    genre,
    synopsis,
    status,
    cover_image,
    rating
)
VALUES (
    100,
    'One Piece Vol. 67: Cool Fight',
    'Eiichiro Oda',
    'Adventure, Fantasy, Action',
    'As a child, Monkey D. Luffy dreamed of becoming King of the Pirates. But his life changed when he accidentally gained the power to stretch like rubber…at the cost of never being able to swim again! Years, later, Luffy sets off in search of the "One Piece," said to be the greatest treasure in the world...',
    NULL,
    '.jpg',
    NULL
);

INSERT INTO volume (
    manga_id,
    title,
    author,
    genre,
    synopsis,
    status,
    cover_image,
    rating
)
VALUES (
    100,
    'One Piece Vol. 68: Pirate Alliance',
    'Eiichiro Oda',
    'Adventure, Fantasy, Action',
    'As a child, Monkey D. Luffy dreamed of becoming King of the Pirates. But his life changed when he accidentally gained the power to stretch like rubber…at the cost of never being able to swim again! Years, later, Luffy sets off in search of the "One Piece," said to be the greatest treasure in the world...',
    NULL,
    '.jpg',
    NULL
);

INSERT INTO volume (
    manga_id,
    title,
    author,
    genre,
    synopsis,
    status,
    cover_image,
    rating
)
VALUES (
    100,
    'One Piece Vol. 69: S.A.D.',
    'Eiichiro Oda',
    'Adventure, Fantasy, Action',
    'Things are looking grim on Punk Hazard as deadly gas set off by a mad scientist envelops the island. Luffy and the rest of the Straw Hats are on a mission to both take down Caesar Clown and escape to safety before the gas can get them!',
    NULL,
    '.jpg',
    NULL
);

INSERT INTO volume (
    manga_id,
    title,
    author,
    genre,
    synopsis,
    status,
    cover_image,
    rating
)
VALUES (
    100,
    'One Piece Vol. 70: Enter Doflamingo',
    'Eiichiro Oda',
    'Adventure, Fantasy, Action',
    'As Luffy and his crew attempt to leave the laboratory, Caesar Clown undergoes a dramatic transformation. Can Luffy actually stop his dreadful ambitions?! And when Doflamingo finally makes his appearance, the situation takes a dramatic turn!!',
    NULL,
    '.jpg',
    NULL
);

INSERT INTO volume (
    manga_id,
    title,
    author,
    genre,
    synopsis,
    status,
    cover_image,
    rating
)
VALUES (
    100,
    'One Piece Vol. : ',
    'Eiichiro Oda',
    'Adventure, Fantasy, Action',
    '',
    NULL,
    '.jpg',
    NULL
);

INSERT INTO volume (
    manga_id,
    title,
    author,
    genre,
    synopsis,
    status,
    cover_image,
    rating
)
VALUES (
    100,
    'One Piece Vol. : ',
    'Eiichiro Oda',
    'Adventure, Fantasy, Action',
    '',
    NULL,
    '.jpg',
    NULL
);

INSERT INTO volume (
    manga_id,
    title,
    author,
    genre,
    synopsis,
    status,
    cover_image,
    rating
)
VALUES (
    100,
    'One Piece Vol. : ',
    'Eiichiro Oda',
    'Adventure, Fantasy, Action',
    '',
    NULL,
    '.jpg',
    NULL
);

INSERT INTO volume (
    manga_id,
    title,
    author,
    genre,
    synopsis,
    status,
    cover_image,
    rating
)
VALUES (
    100,
    'One Piece Vol. : ',
    'Eiichiro Oda',
    'Adventure, Fantasy, Action',
    '',
    NULL,
    '.jpg',
    NULL
);

INSERT INTO volume (
    manga_id,
    title,
    author,
    genre,
    synopsis,
    status,
    cover_image,
    rating
)
VALUES (
    100,
    'One Piece Vol. : ',
    'Eiichiro Oda',
    'Adventure, Fantasy, Action',
    '',
    NULL,
    '.jpg',
    NULL
);

INSERT INTO volume (
    manga_id,
    title,
    author,
    genre,
    synopsis,
    status,
    cover_image,
    rating
)
VALUES (
    100,
    'One Piece Vol. : ',
    'Eiichiro Oda',
    'Adventure, Fantasy, Action',
    '',
    NULL,
    '.jpg',
    NULL
);

INSERT INTO volume (
    manga_id,
    title,
    author,
    genre,
    synopsis,
    status,
    cover_image,
    rating
)
VALUES (
    100,
    'One Piece Vol. : ',
    'Eiichiro Oda',
    'Adventure, Fantasy, Action',
    '',
    NULL,
    '.jpg',
    NULL
);

INSERT INTO volume (
    manga_id,
    title,
    author,
    genre,
    synopsis,
    status,
    cover_image,
    rating
)
VALUES (
    100,
    'One Piece Vol. : ',
    'Eiichiro Oda',
    'Adventure, Fantasy, Action',
    '',
    NULL,
    '.jpg',
    NULL
);

INSERT INTO volume (
    manga_id,
    title,
    author,
    genre,
    synopsis,
    status,
    cover_image,
    rating
)
VALUES (
    100,
    'One Piece Vol. : ',
    'Eiichiro Oda',
    'Adventure, Fantasy, Action',
    '',
    NULL,
    '.jpg',
    NULL
);

INSERT INTO volume (
    manga_id,
    title,
    author,
    genre,
    synopsis,
    status,
    cover_image,
    rating
)
VALUES (
    100,
    'One Piece Vol. : ',
    'Eiichiro Oda',
    'Adventure, Fantasy, Action',
    '',
    NULL,
    '.jpg',
    NULL
);

INSERT INTO volume (
    manga_id,
    title,
    author,
    genre,
    synopsis,
    status,
    cover_image,
    rating
)
VALUES (
    100,
    'One Piece Vol. : ',
    'Eiichiro Oda',
    'Adventure, Fantasy, Action',
    '',
    NULL,
    '.jpg',
    NULL
);

INSERT INTO volume (
    manga_id,
    title,
    author,
    genre,
    synopsis,
    status,
    cover_image,
    rating
)
VALUES (
    100,
    'One Piece Vol. : ',
    'Eiichiro Oda',
    'Adventure, Fantasy, Action',
    '',
    NULL,
    '.jpg',
    NULL
);

INSERT INTO volume (
    manga_id,
    title,
    author,
    genre,
    synopsis,
    status,
    cover_image,
    rating
)
VALUES (
    100,
    'One Piece Vol. : ',
    'Eiichiro Oda',
    'Adventure, Fantasy, Action',
    '',
    NULL,
    '.jpg',
    NULL
);

INSERT INTO volume (
    manga_id,
    title,
    author,
    genre,
    synopsis,
    status,
    cover_image,
    rating
)
VALUES (
    100,
    'One Piece Vol. : ',
    'Eiichiro Oda',
    'Adventure, Fantasy, Action',
    '',
    NULL,
    '.jpg',
    NULL
);

INSERT INTO volume (
    manga_id,
    title,
    author,
    genre,
    synopsis,
    status,
    cover_image,
    rating
)
VALUES (
    100,
    'One Piece Vol. : ',
    'Eiichiro Oda',
    'Adventure, Fantasy, Action',
    '',
    NULL,
    '.jpg',
    NULL
);

INSERT INTO volume (
    manga_id,
    title,
    author,
    genre,
    synopsis,
    status,
    cover_image,
    rating
)
VALUES (
    100,
    'One Piece Vol. : ',
    'Eiichiro Oda',
    'Adventure, Fantasy, Action',
    '',
    NULL,
    '.jpg',
    NULL
);

INSERT INTO volume (
    manga_id,
    title,
    author,
    genre,
    synopsis,
    status,
    cover_image,
    rating
)
VALUES (
    100,
    'One Piece Vol. : ',
    'Eiichiro Oda',
    'Adventure, Fantasy, Action',
    '',
    NULL,
    '.jpg',
    NULL
);