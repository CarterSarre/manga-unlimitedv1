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
	comment TEXT NOT NULL,
	date_posted DATE DEFAULT GETDATE()
);
CREATE TABLE forum_post  (
	post_id INT IDENTITY(100, 1) PRIMARY KEY,
	user_id INT REFERENCES users (user_id),
	title VARCHAR(50) NOT NULL,
	description TEXT NOT NULL,
	date_posted DATE DEFAULT GETDATE()
);
CREATE TABLE forum_comment  (
	comment_id INT IDENTITY(100, 1) PRIMARY KEY,
	post_id INT REFERENCES forum_post (post_id),
	user_id INT REFERENCES users (user_id),
	comment VARCHAR(300) NOT NULL,
	date_posted DATE DEFAULT GETDATE()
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
    'One Piece Vol. 71: Coliseum of Scoundrels',
    'Eiichiro Oda',
    'Adventure, Fantasy, Action',
    'Luffy and his crew have infiltrated the kingdom of Dressrosa in order to destroy Doflamingo’s Smile factory. But Luffy is quickly distracted when a fighting tournament opens with a certain special Devil Fruit as the prize! Can the Straw Hats fend off Doflamingo’s henchmen along with some of the world’s strongest warriors?!',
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
    'One Piece Vol. 72: Dressrosa''s Forgotten',
    'Eiichiro Oda',
    'Adventure, Fantasy, Action',
    'Luffy and his crew arrive in the kingdom of Dressrosa where Doflamingo has prepared a clever trap for them. Can Trafalgar Law get them out of trouble? And will Luffy win the fighting tournament and claim the prize, his late brother’s Flame-Flame Fruit?',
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
    'One Piece Vol. 73: Operation Dressrosa S.O.P.',
    'Eiichiro Oda',
    'Adventure, Fantasy, Action',
    'Trouble is everywhere in the mysterious kingdom of Dressrosa. As his crew searches for a way to stop the island’s tyrant, Doflamingo, Luffy continues his quest to win back the Flame-Flame Fruit. But when he learns more about Rebecca and the true history of the kingdom, how will it affect his plans?',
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
    'One Piece Vol. 74: Ever at Your Side',
    'Eiichiro Oda',
    'Adventure, Fantasy, Action',
    'Operation S.O.P. is in full effect! Usopp and the others search for a way to undo the magic that has turned so many of the people of Dressrosa into toys. Meanwhile, Luffy heads toward the palace with the goal of taking down the source of all the trouble, Doflamingo!',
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
    'One Piece Vol. 75: Repaying the Debt',
    'Eiichiro Oda',
    'Adventure, Fantasy, Action',
    'Thanks to Usopp’s accidental heroic feat, Sugar has been knocked out cold! And now with all the toy slaves finally freed, the island of Dressrosa descends into a major panic! As the rage of Doflamingo keeps increasing, he unleashes a most devious plan in retaliation!',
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
    'One Piece Vol. 76: Just Keep Going',
    'Eiichiro Oda',
    'Adventure, Fantasy, Action',
    'As Luffy and the Straw Hats battle it out with the Doflamingo family, we flash back to the childhood of Trafalgar Law. What made him the man he is today, and what is the cause of the grudge he bears against Doflamingo?',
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
    'One Piece Vol. 77: Smile',
    'Eiichiro Oda',
    'Adventure, Fantasy, Action',
    'Thirteen years ago, Trafalgar Law was a young boy with an incurable, deadly illness. He credits his survival to Corazon, but what exactly happened? The secrets of Law''s past are finally revealed. Meanwhile, back in the present, the battle for Dressrosa continues to heat up!',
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
    'One Piece Vol. 78: Champion of Evil',
    'Eiichiro Oda',
    'Adventure, Fantasy, Action',
    'With the fate of the people of Dressrosa on the line, the Straw Hats and their allies enter the final phase of the battle against the evil Doflamingo family. But when Luffy faces off against the toughest enemy he''s ever met, he''ll have to reveal a brand-new ability!',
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
    'One Piece Vol. 79: Lucy!!',
    'Eiichiro Oda',
    'Adventure, Fantasy, Action',
    'The battle between Luffy and Doflamingo enters the final round. Luffy remains confident, but he''ll need the aid of the people of Dressrosa if he is to have any hope of toppling this terrible tyrant. Can peace finally arrive for the long-suffering citizens of this island?!',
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
    'One Piece Vol. 80: Opening Speech',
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
    'One Piece Vol. 81: Let''s Go See the Cat Viper',
    'Eiichiro Oda',
    'Adventure, Fantasy, Action',
    'The Straw Hat crew is reunited again in Zou, but this animal kingdom is already in a state of collapse when Luffy gets there. As the mystery of the events that transpired on Zou is slowly unraveled, new questions arise about Sanji’s background...',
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
    'One Piece Vol. 82: The World Is Restless',
    'Eiichiro Oda',
    'Adventure, Fantasy, Action',
    'Luffy and crew are shocked to learn that the Minks were hiding Raizo all along! But just why were the Minks so loyal to this mysterious ninja? When the Straw Hats learn the truth, they''ll need to set their sights on taking down one of the four pirate emperors!',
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
    'One Piece Vol. 83: Emperor of the Sea, Charlotte Linlin',
    'Eiichiro Oda',
    'Adventure, Fantasy, Action',
    'Luffy and crew land on Whole Cake Island to take back Sanji! Meanwhile, the preparations continue for Sanji’s wedding—including the arrival of the groom’s family! It’s gonna take more than luck for the Straw Hats to survive against the forces of Big Mom and rescue their crewmate!',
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
    'One Piece Vol. 84: Luffy Vs. Sanji',
    'Eiichiro Oda',
    'Adventure, Fantasy, Action',
    'Thanks to some dirty tricks, the Vinsmokes have Sanji trapped. Will he really be doomed to his fate as a pawn in a political marriage?! Meanwhile, what will happen to Luffy and the gang as they fight against some of Big Mom''s strongest officers?',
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
    'One Piece Vol. 85: Liar',
    'Eiichiro Oda',
    'Adventure, Fantasy, Action',
    'With Sanji forced into a political marriage by his scheming family, Luffy and members of the Straw Hats enter enemy territory to try to rescue him. But up against Big Mom, an Emperor of the Sea, do they even stand a chance?',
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
    'One Piece Vol. 86: Emperor Assassination Plan',
    'Eiichiro Oda',
    'Adventure, Fantasy, Action',
    'The full plan to take down Big Mom is finally revealed, but can Luffy’s team actually pull off this tremendous challenge? The Straw Hats will need to work with some allies they don''t even trust if they hope to suceed. But first things first: how will they crash the biggest wedding in the pirate world?!',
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
    'One Piece Vol. 87: Bittersweet',
    'Eiichiro Oda',
    'Adventure, Fantasy, Action',
    'The plan to assassinate Big Mom fails in the most spectacular way! And now Luffy and his co-conspirators are in a major bind. Big Mom is furious and her fearsome pirate crew is out for blood. Can the Straw Hats find a way to escape to safety?!',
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
    'One Piece Vol. 88: Lion',
    'Eiichiro Oda',
    'Adventure, Fantasy, Action',
    'Luffy continues his clash with General Katakuri, one of the toughest enemies he''s ever faced. What can Luffy do against a foe who dodges his every move? Meanwhile, the other Straw Hats are on the verge of total destruction as an angry Big Mom bears down on them!',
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
    'One Piece Vol. 89: Bad End Musical',
    'Eiichiro Oda',
    'Adventure, Fantasy, Action',
    'Big Mom’s hunger pangs have turned her into an unstoppable force of destruction and she has her eyes on the Thousand Sunny. The only thing that has any chance of stopping her is a giant wedding cake Sani is helping construct, but can they get it to her in time? Meanwhile, Luffy''s battle against Katakuri heads to a climactic finish!',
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
    'One Piece Vol. 90: Sacred Marijoa',
    'Eiichiro Oda',
    'Adventure, Fantasy, Action',
    'The Straw Hats'' flag floats on the water... Have they fallen at last to the relentless assault of Big Mom''s deadly pirates?! Or can they escape and finally make their way to the mysterious country of Wano? Meanwhile, the world''s leaders assemble for the Reverie. What is the world government plotting?',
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
    'One Piece Vol. 91: Adventure in the Land of Samurai',
    'Eiichiro Oda',
    'Adventure, Fantasy, Action',
    'Luffy has just landed in Wano and he’s already lost his crew! After a chance meeting with a young girl, he begins to learn more about this strange new land. But mysteries still remain. Where are his scattered teammates?! And what’s the shocking truth hiding within this country of samurai?!',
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
    'One Piece Vol. 92: Introducing Komurasaki The Oiran',
    'Eiichiro Oda',
    'Adventure, Fantasy, Action',
    'The Straw Hats are just starting to get their bearings in the mysterious samurai kingdom of Wano when Kaido makes his grand appearance as a flying dragon! Kaido is known as the strongest creature alive, so the smart move would be not to antagonize him. But since when does Luffy do the smart thing?!',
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
    'One Piece Vol. 93: The Star Of Ebisu',
    'Eiichiro Oda',
    'Adventure, Fantasy, Action',
    'Robin infiltrates the Shogun’s palace in order to collect valuable intelligence, but she’s quickly spotted by Orochi''s henchmen. Can she be ninja-like and make a stealthy escape? Meanwhile, after his painful defeat by Kaido, how will Luffy escape the excavation labor camp?!',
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
    'One Piece Vol. 94: A Soldier''s Dream',
    'Eiichiro Oda',
    'Adventure, Fantasy, Action',
    'The Straw Hats’ adventures in the samurai kingdom of Wano keep getting crazier! And when they learn the horrible truth about the Smile fruits, their fury explodes!! Meanwhile, Luffy’s still stuck in the labor camp with a whole army trying to kill him. Can he use this opportunity to get even stronger?',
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
    'One Piece Vol. 95: Oden''s Adventure',
    'Eiichiro Oda',
    'Adventure, Fantasy, Action',
    'Kaido is already the strongest creature in the world—and he’s about to form an alliance that would make his Animal Kingdom pirates even more powerful!! Meanwhile, Luffy and the Straw Hats continue to recruit members to their side. But unbeknownst to them, the balance of power in the world is beginning to change...',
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
    'One Piece Vol. 96: I Am Oden, And I Was Born To Boil',
    'Eiichiro Oda',
    'Adventure, Fantasy, Action',
    'During his journey with Whitebeard’s crew, Oden encounters the legendary future pirate king Gold Roger! What does their meeting mean for the world? And what has Orochi been up to while Oden was gone from Wano?!',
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
    'One Piece Vol. 97: My Bible',
    'Eiichiro Oda',
    'Adventure, Fantasy, Action',
    'With the raid on Onigashima in sight, Kanjuro’s betrayal is revealed. He’s kidnapped Momonosuke! While the samurai are in shock, Luffy, Law and Kid work together to bring a ray of hope. It’s time to take on Kaido and save Wano!!',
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
    'One Piece Vol. 98: Vassals Of Glory',
    'Eiichiro Oda',
    'Adventure, Fantasy, Action',
    'As the battle of Onigashima heats up, Kaido’s daughter Yamato actually wants to join Luffy’s side. Meanwhile, Kaido reveals his grand plans and, together with Big Mom, prepares to plunge the entire world into fear!',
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
    'One Piece Vol. 99: Straw Hat Luffy',
    'Eiichiro Oda',
    'Adventure, Fantasy, Action',
    'As Luffy heads to the top of Onigashima for a direct confrontation with Kaido, the rest of the Straw Hats fight their own battles. The numbers aren’t on their side, but perhaps some surprise allies will help even the odds!',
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
    'One Piece Vol. 100: Color Of The Supreme King',
    'Eiichiro Oda',
    'Adventure, Fantasy, Action',
    'The big powers converge as Luffy, Law, and Kid face off against Kaido and Big Mom. Is there any hope of victory against this ultimate alliance?! Onigashima quakes with power as some of the fiercest pirates in the world go head-to-head!!',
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
    'One Piece Vol. 101: The Stars Take The Stage',
    'Eiichiro Oda',
    'Adventure, Fantasy, Action',
    'It’s a family brawl as Kaido faces off against Yamato! But Kaido and his powerful pirates aren’t going to go down easily, even against the Straw Hats’ best fighters. The key to victory may be the peculiar ability of a young girl!',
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
    'One Piece Vol. 102: The Pivotal Clash',
    'Eiichiro Oda',
    'Adventure, Fantasy, Action',
    'Luffy is back to face Kaido once again, but does he stand any more of a chance in this rematch against the strongest man alive? On other parts of the island, Sanji and Zolo go up against Kaido’s strongest warriors. Both will need to raise their fighting skills in order to overcome these adversaries!',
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
    'One Piece Vol. 103: Warrior of Liberation',
    'Eiichiro Oda',
    'Adventure, Fantasy, Action',
    'As Sanji and Zolo defeat the two remaining Lead Performers of the Animal Kingdom pirates, the battle intensifies between Luffy and Kaido! Meanwhile, Kid and Law are locked in a furious melee with Big Mom. Can the upstarts defeat two reigning Emperors of the Sea?!',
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
    'One Piece Vol. 104: Shogun of Wano Country, Kozuki Momonosuke',
    'Eiichiro Oda',
    'Adventure, Fantasy, Action',
    'As the battle between Luffy and Kaido enters the final round, everyone in Wano puts their lives on the line to protect their home. But even if Luffy can actually secure victory, will there be anything left for a new shogun to rule?',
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
    'One Piece Vol. 105: Luffy''s Dream',
    'Eiichiro Oda',
    'Adventure, Fantasy, Action',
    'With Kaido defeated and Wano saved, it’s time for Luffy and his Straw Hat crew to depart for their next adventure. But big changes are happening all around the world, including the promotion of some new Emperors of the Sea!',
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
    'One Piece Vol. 106: A Genius'' Dream',
    'Eiichiro Oda',
    'Adventure, Fantasy, Action',
    'Luffy and crew arrive on the mysterious island of Egghead! There, they find Dr. Vegapunk’s laboratory and all sorts of futuristic wonders. But when CP0 arrives to assassinate Vegapunk, a new adventure is kicked off!',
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
    'One Piece Vol. 107: The Hero of Legend',
    'Eiichiro Oda',
    'Adventure, Fantasy, Action',
    'Having learned too much of the world’s history, Dr. Vegapunk is now the target of the CP0 assassins. Vegapunk’s only hope may be to ask for help from Luffy and the Straw Hat crew, but where are they? Chaos erupts on Egghead Island as the world government sends some powerful reinforcements.',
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
    'One Piece Vol. 108: Better Off Dead in This World',
    'Eiichiro Oda',
    'Adventure, Fantasy, Action',
    'As Luffy and crew try to escape Egghead, the navy’s armada surrounds the island. Leading the charge is Admiral Kizaru and a member of the mysterious Five Elders. Can the Straw Hats survive as the greatest battle in the world is about to break out?',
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
    'One Piece Vol. 109: On Your Side',
    'Eiichiro Oda',
    'Adventure, Fantasy, Action',
    'Saint Saturn, who stole Father Kuma''s memories, appears in front of him! Bonnie, who knows the whole story, thrusts her blade at him in anger! However, the attack does not work, and she falls into a desperate situation, but an unbelievable sight... !? An ocean adventure romance that revolves around “a great hidden treasure”!!',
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
    101,
    'Berserk',
    'Kentaro Miura',
    'Dark Fantasy, Epic Fantasy, Sword and Sorcery',
    'Meet the relentless swordsman, Guts, in this first entry in the New York Times bestselling adult fantasy-horror manga!

	Guts is the Black Swordsman, a feared warrior spoken of only in whispers. Bearer of a gigantic sword, an iron hand, and the scars of countless battles and tortures, his flesh is also indelibly marked with The Brand, an unholy symbol that draws the forces of darkness to him and dooms him as their sacrifice. 

	But Guts won''t take his fate lying down; he''ll cut a crimson swath of carnage through the ranks of the damned—and anyone else foolish enough to oppose him! Accompanied by Puck the Elf, more an annoyance than a companion, Guts relentlessly follows a dark, bloodstained path that leads only to death...or vengeance.',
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
    101,
    'Berserk: Volume 1',
    'Kentaro Miura',
    'Dark Fantasy, Epic Fantasy, Sword and Sorcery',
    'Meet the relentless swordsman, Guts, in this first entry in the New York Times bestselling adult fantasy-horror manga!

	Guts is the Black Swordsman, a feared warrior spoken of only in whispers. Bearer of a gigantic sword, an iron hand, and the scars of countless battles and tortures, his flesh is also indelibly marked with The Brand, an unholy symbol that draws the forces of darkness to him and dooms him as their sacrifice. 

	But Guts won''t take his fate lying down; he''ll cut a crimson swath of carnage through the ranks of the damned—and anyone else foolish enough to oppose him! Accompanied by Puck the Elf, more an annoyance than a companion, Guts relentlessly follows a dark, bloodstained path that leads only to death...or vengeance.',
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
    101,
    'Berserk: Volume 2',
    'Kentaro Miura',
    'Dark Fantasy, Epic Fantasy, Sword and Sorcery',
    'The evil Count uses his dark powers to transform a defeated guard captain into an inhuman horror to combat Guts, the Black Swordsman. Puck, Guts’ pint-sized fairy sidekick, is captured when he attempts to stop an old doctor’s execution, and he is given as a gift to the count’s daughter, a sweet girl in a gilded cage, imprisoned by her father in her own room. Guts, determined to make mincemeat of the Count, assaults the castle and carves a swath of blood-soaked destruction through the Count’s minions. Face-to-face with the Black Swordsman at last, the Count reveals his true form, and even Guts’ super-sized sword may not be big enough to contend with this demonic monstrosity!',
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
    101,
    'Berserk: Volume 3',
    'Kentaro Miura',
    'Dark Fantasy, Epic Fantasy, Sword and Sorcery',
    'Contains volumes seven, eight, and nine of the manga series "Berserk." First, as the Band of the Hawk continue to aid Midland, warriors Guts and Casca fall from a cliff into a raging river. As Guts tends to Casca''s wounds, Casca reveals how she was inducted into the Band of the Hawk. Then, as the war between Midland and Chuder draws to an end, those who seek to rise to power within Midland see Griffith, the leader of the Band of the Hawk, as an obstacle. Finally, his judgment clouded by the loss of his companion, Griffith finds solace in the arms of the King''s daughter. When the King finds out, he sends Griffith to the dungeon and torture chamber, leaving the Band of the Hawk open to attack from Midland''s army.',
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
    101,
    'Berserk: Volume 4',
    'Kentaro Miura',
    'Dark Fantasy, Epic Fantasy, Sword and Sorcery',
    'Now that the evil Count has been killed and dragged to Hell by the demon lords of the Godhand, Guts, the Black Swordsman, hooks up with his former benefactor, the mercenary Gambino. But it’s a deadly reunion, one that nearly takes Guts’ life. The following years see Guts wandering from battlefield to battlefield, where his awesome skills as a slayer catch the eye of both warring parties, including the legendary Griffith, warrior leader of the Band of the Hawk, who is eager to test his combat skills against those of the Black Swordsman. As usual, anytime that Guts is involved there will be hell to pay!',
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
    101,
    'Berserk: Volume 5',
    'Kentaro Miura',
    'Dark Fantasy, Epic Fantasy, Sword and Sorcery',
    'He is Guts, the Black Swordsman, a warrior of legendary prowess — relentless, fearless, merciless. As cold and brutal as the iron of the massive sword he wields. Bent on revenge against the unholy forces that have branded him for sacrifice, but especially on Griffith, one of the demon lords of the Godhand. But Griffith was once a man, the leader of the Hawks, a renowned cadre of elite fighters with a young Guts as its fiercest champion. Though forged in a crucible of cruelty and violence, nothing could prepare Guts for a confrontation with Nosferatu Zodd, a superhuman beast who slaughters Guts’ comrades as easily as a scythe cuts wheat. Even Guts and Griffith are no match for the abomination’s power...but something Griffith wears around his neck may well be!',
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
    101,
    'Berserk: Volume 6',
    'Kentaro Miura',
    'Dark Fantasy, Epic Fantasy, Sword and Sorcery',
    'Back in the day, Guts the Black Swordsman was a top slayer for The Band of the Hawk, an elite mercenary unit led by Griffith, whose calm demeanor and callow beauty belied his fighting prowess and steel will. While in a king’s employ, the attraction between the king’s daughter and Griffith and the growing favor of the king towards the Hawk leader raises the hackles of the king’s jealous son, who plots to have Griffith summarily assassinated. But if the plot fails, the king’s son will likely have to deal with Guts and his titanic broadsword, and the results of such confrontations are rarely pretty... or easy to clean up.',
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
    101,
    'Berserk: Volume 7',
    'Kentaro Miura',
    'Dark Fantasy, Epic Fantasy, Sword and Sorcery',
    'Two feudal kingdoms, Midland and Chuder, battle for supremacy in what will become the final clash in a century-long struggle. Spearheading the Midland forces is the Band of the Hawk, a legendary cadre of elite mercenaries led by the charismatic Griffith and with the fearless Guts as its berserker champion. The Hawks'' ferocity, courage, and fearsome skills - not to mention Guts'' enormous broadsword - are just what Midland needs to turn the bloody tide, but during the fray, Guts and Griffith''s most trusted lieutenant, Casca, fall together from a cliff into a raging river. Miraculously, both barely survive, and Guts tends to Casca''s wounds as she tells of having her life saved by Griffith, her induction into the Band of the Hawk, and her deep feelings toward Griffith. She even seems to finally be warming up to the grim Guts. But this greeting-card moment won''t last long, for Chuder warriors are on the prowl, and the only greetings they carry are on the points of their spears!',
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
    101,
    'Berserk: Volume 8',
    'Kentaro Miura',
    'Dark Fantasy, Epic Fantasy, Sword and Sorcery',
    'The century-spanning war between Midland and Chuder continues unabated. The two warring kingdoms, vying for supremacy, launch headfirst into what will become the final battle. Leading the Midland forces are the Band of the Hawk, lead by the charismatic Griffith, with the fearless Guts as his trusted champion. But should the Hawks triumph again on the battlefield, the war with Chuder may end, but the secret war within Midland may begin as those who seek to rise within the court see the ambitious Griffith as an obstacle to obtaining power. And nothing is more formidable than an enemy unseen!',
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
    101,
    'Berserk: Volume 9',
    'Kentaro Miura',
    'Dark Fantasy, Epic Fantasy, Sword and Sorcery',
    'Griffith, charismatic leader of the elite mercenary Band of the Hawk, has seen better days. His fearless champion, Guts, has left the Band, defeating Griffith in personal combat as his ticket out. With his judgment clouded by this unthinkable humiliation, Griffith eases his pain in the arms of the daughter of Midland’s king. But the King doesn’t take kindly to an employee picking the royal flowers, and the next stop for Griffith is the dungeon and the torture rack! Without Griffith and Guts, the Hawks become easy prey for Midland’s army, and the AWOL Guts may be the only answer to the Hawks'' — and Griffith’s — lethal problems.',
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
    101,
    'Berserk: Volume 10',
    'Kentaro Miura',
    'Dark Fantasy, Epic Fantasy, Sword and Sorcery',
    'Warrior supreme Guts has returned, and just in time to save the weakened Band of the Hawk from certain destruction… and to form an intimate bond with the beautiful warrior Casca. But job one is to find a way to free Griffith, the Hawks'' leader, from the dank dungeons and round-the-clock tortures of the Hawks'' former benefactor, the King of Midland. But while the flayed and starved Griffith may be in isolation, he is not alone. Horrors beyond imagination await Guts and the Hawks in the catacombs, and those who die may just be the lucky ones!',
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
    101,
    'Berserk: Volume 11',
    'Kentaro Miura',
    'Dark Fantasy, Epic Fantasy, Sword and Sorcery',
    'The Band of the Hawk — what''s left of them — are on the run, Guts and Casca having rescued the Hawks'' leader, Griffith, from the horrors of the King of Midland''s dungeons. Starved, tortured mercilessly and imprisoned in an iron mask, Griffith hangs to life and sanity by a thread… and he''ll be no help against the King''s latest charges sent to bring him back to pay for his dalliance with the King''s daughter. Now the depleted Hawks will have to face the Knights of the Black Dog, led by the merciless, bestial Wyald… one bad dog who''s even worse when he unleashes the beast within!',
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
    101,
    'Berserk: Volume 12',
    'Kentaro Miura',
    'Dark Fantasy, Epic Fantasy, Sword and Sorcery',
    'The Band of the Hawks’ rescue of their leader, Griffith, has brought them no ease. Broken beyond healing, a frail ghost of his former glory, Griffith is now more an object of pity than a man, and the Hawks, who’ve grimly hung together under duress and death during his absence, are now on the verge of splintering to the winds. But Griffith’s dreams and ambitions, built on the bodies of his troops and the countless enemies they have slain, have not gone unnoticed in the spirit realm, and though Griffith has nowhere to go as a man, he may yet have a future . . . a future borne on jet-black wings in the company of the demon lords of the Godhand!',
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
    101,
    'Berserk: Volume 13',
    'Kentaro Miura',
    'Dark Fantasy, Epic Fantasy, Sword and Sorcery',
    'The Band of the Hawk may have been the most formidable band of fighters around, but when matched up against an army of abyssal monstrosities, earthly fighting skills don’t amount to a hill of beans. The Hawks’ tortured and mutilated former leader, Griffith, has used the accursed Crimson Behelit to open the gates to a shadowy realm of unspeakable horrors, the realm of the demon lords of the Godhand, who are willing to transform Griffith into a being of terrible power and majesty as long as Griffith is willing to give up his former command as sacrifices in the Invocation of Doom. But nobody takes down the Hawks without a fight, and their berserker champion, Guts, will take on anything Hell can throw at him in order to save his lover, Casca, from the sordid violations that only Hell can offer.',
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
    101,
    'Berserk: Volume 14',
    'Kentaro Miura',
    'Dark Fantasy, Epic Fantasy, Sword and Sorcery',
    'The once unbeatable Band of the Hawk is smashed, and their former leader, Griffith, has made an unholy pact with the demon lords of the Godhand, sacrificing his former troops to resurrect his crippled body and ascend to stand in power beside these profane gods. The Invocation of Doom has unleashed a plague of unspeakable horrors upon the earth, and the first battle not only shatters the Hawks, but the hand of their champion, Guts, and the mind of their captain and Guts’ lover, Casca. And while time may heal some of Guts’ wounds, it will not heal his desire for vengeance. And his discovery of a gigantic, dragon-slaying sword might be just the ticket to deal out some king-sized payback!',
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
    101,
    'Berserk: Volume 15',
    'Kentaro Miura',
    'Dark Fantasy, Epic Fantasy, Sword and Sorcery',
    'From his days as a young mercenary to his time as captain of the Band of the Hawks’ Raiders, Guts’s life has been defined by his ability to fight and his will to win. Now cursed with the Brand of Sacrifice — a sigil that will forever mark him as prey for the damned — and with his companions dead, his lover’s mind destroyed and his one-time commander and friend reborn as a malevolent demon lord, it seems that more than ever Guts must rely upon his instinct to survive. But Hell has many faces, and when what appears to be an innocent country village proves to be a den of tragic secrets, the horror of a fairy tale perverted by pain and hate may prove to be more than Guts can handle!',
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
    101,
    'Berserk: Volume 16',
    'Kentaro Miura',
    'Dark Fantasy, Epic Fantasy, Sword and Sorcery',
    'Warrior supreme Guts has been marked for sacrifice to the armies of the damned, and now he has the blood of a village of possessed children on his hands — a horde of elf-demons straight out of a fairy-tale fever dream. But now Guts must deal with the Queen of the Elves herself, and though she may be cute as a button, she has hideous power and lethal intent, and in her wake, no one lives happily ever after!',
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
    101,
    'Berserk: Volume 17',
    'Kentaro Miura',
    'Dark Fantasy, Epic Fantasy, Sword and Sorcery',
    'Warrior supreme Guts, the Black Swordsman, has seen better days — and more popular — in the kingdom of Midland, a land he once defended as captain of the Band of the Hawk. But the Hawks were betrayed and slaughtered, and now the hyolier-than-thou Holy Iron Chain Knights have captured Guts and plan to whip some repentance into him — literally. But Guts isn’t so easily held at bay, at when he manages to escape with the Holy Knights’ leader, Farnese, as his hostage, the demons that are drawn to Guts’ Brand of Sacrifice are all too willing to show her the teeming darkness in her own soul!',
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
    101,
    'Berserk: Volume 18',
    'Kentaro Miura',
    'Dark Fantasy, Epic Fantasy, Sword and Sorcery',
    'Hell has broken loose in the kingdom of Midland. On the death of Midland''s king comes invasion, demonic forces seem to be on the rise, underground pagan cults are running wild, and the church is busily rounding up and teaching heretics the errors of their ways. While, Guts is busy testing out his newly repaired sword on the invaders, his former captain and lover, Casca, her mind wrecked by her unholy tryst with the demon lord, has fallen in with a rough crowd who don''t exactly wish her well. But she, like Guts, is marked with the Brand of Sacrifice, and her abusers may soon find themselves face-to-face with the unholy abominations that are inexorably drawn to the Brand!',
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
    101,
    'Berserk: Volume 19',
    'Kentaro Miura',
    'Dark Fantasy, Epic Fantasy, Sword and Sorcery',
    'The bewildered and near-mad Casca, former captain of the Band of the Hawk — and former lover of Guts, the Black Swordsman — has been adopted by Midland’s pagan cults as a witch, due to her demonic Mark of Sacrifice. But the Holy Iron Chain Knights campaign to rid the kingdom of heretics by any means necessary puts Casca in mortal danger, and Guts is having none of it, But all parties involved may end up with more than they bargained for as demonic spirits, drawn to Casca’s brand, begin to possess the heretics and unleash the forces of hell. But hell hath no fury like the Black Swordsman!',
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
    101,
    'Berserk: Volume 20',
    'Kentaro Miura',
    'Dark Fantasy, Epic Fantasy, Sword and Sorcery',
    'The Black Swordsman Guts’ former captain and lover, Casca, has been taken by the Holy Iron Chain Knights to the "Tower of Conviction" of the fanatic torturer of the Holy See, Mozgus, who plans to treat the rumored witch to the proper agonies of the damned, but Guts is on his way to rescue Casca and dish out some chastisement of his own on any who get in his way. But forces in the demonic realms are in motion and are being drawn to the torture tower in what may be a prelude to a second Eclipse and an unprecedented release of malign spirits into the world!',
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
    101,
    'Berserk: Volume 21',
    'Kentaro Miura',
    'Dark Fantasy, Epic Fantasy, Sword and Sorcery',
    'Guts, the feared Black Swordsman, is on the rampage — and it''s personal. Mozgus, the malefic master Inquisitor of the Holy See, in his murderous campaign against heretics, has captured Guts'' former lover Casca and has her at the ready to be burned at the stake in the Tower of Conviction, little knowing that Casca''s demonic Mark of Sacrifice is drawing hideous dark powers to the Tower. It''ll take everything Guts has and more to defeat Mozgus — who is much, much more than a man — and even if he can, will he be able to save Casca from the hordes of Hell amidst the inquisitor''s disintegrating citadel?',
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
    101,
    'Berserk: Volume 22',
    'Kentaro Miura',
    'Dark Fantasy, Epic Fantasy, Sword and Sorcery',
    'The world of Guts, the Black Swordsman, is changing in a hurry. Though a demonic maelstrom has leveled the dreaded Tower of Conviction and ended the reign of terror of its grand inquisitor, Mozgus, peace has not returned to Midland. The Tower’s fall has heralded the unexpected return of Griffith, Guts former leader, last seen transformed from a shattered husk into one of the demon lords of the Godhand. but Griffith looks like his old self again — and with his dreams of carving out a kingdom by his own hand still intact. He’s raising a new Band of the Hawk, but this time he’s recruiting from the dark side to fulfill his deadly destiny!',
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
    101,
    'Berserk: Volume 23',
    'Kentaro Miura',
    'Dark Fantasy, Epic Fantasy, Sword and Sorcery',
    'Desperate as Guts, the Black Swordsman, has been to reunite with his former captain and lover, the now-mad Casca, he’s quickly learning that being together is as dangerous as being apart. What should be a simple journey to the safety of Puck’s homeland proves to be a gauntlet of perils, as the Mark of Sacrifice each bears brings the fury of Hell down upon them, and Guts discovers that in his darkest moments he himself is the greatest danger to the woman he loves.',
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
    101,
    'Berserk: Volume 24',
    'Kentaro Miura',
    'Dark Fantasy, Epic Fantasy, Sword and Sorcery',
    'Desperate to find a sanctuary where his lover, Casca, will be safe from the demons drawn to her Brand of Sacrifice, Guts the Black Swordsman pushes his motley band of followers onward towards fairy Puck’s homeland, Elfhelm. With new allies who make their home in a mystically guarded woodland paradise, Guts’ goal seems within reach, but danger lurks in the shadows of even the most dazzling utopias, and even fairy witchery may not protect the wondrous kingdom from an army of marauding, murderous trolls!',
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
    101,
    'Berserk: Volume 25',
    'Kentaro Miura',
    'Dark Fantasy, Epic Fantasy, Sword and Sorcery',
    'Guts the Black Swordsman just can''t seem to find a little peace. On his way to the idyllic tranquility of his miniature pal Puck''s homeland of Elfhelm, Guts and his companions, at the behest of a local witch, assist a village beset by a plague of hideous and deadly trolls. Assisted by the witch''s disciple, Schierke, the warrior band manages to turn the tide against the beasts, but when a monstrous ogre hits town, a tide of another kind is needed, a mystic flood to wash the town clean. But when Casca and Farnese are carried away by the flood, they become prisoners in the troll''s den, where a fate far worse than any imaginable death awaits!',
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
    101,
    'Berserk: Volume 26',
    'Kentaro Miura',
    'Dark Fantasy, Epic Fantasy, Sword and Sorcery',
    'Guts, the Black Swordsman, goes from the frying pan to the fire as he must enter the mating chamber in the horrifying lair of trolls to rescue his love, Casca, and the Lady Farnese from the loathsome attentions of the hideous beasts. But while even an army of trolls cannot stand against Guts''s boundless fury, the mightiest of warriors is no match for a demon lord. And so when Slan of the Godhand manifests from the entrails of slain trolls and takes Guts into her deadly embrace, Guts discovers he may not only be fighting for his life, but for his very soul!',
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
    101,
    'Berserk: Volume 27',
    'Kentaro Miura',
    'Dark Fantasy, Epic Fantasy, Sword and Sorcery',
    'Now equipped with the mystical Berserker Armor, Guts fights on against the dragon-form of Grunbeld and his legion of fanatic apostle soldiers. But the very armor that holds Guts together — in a nightmarishly literal sense — might be the last straw that tears his tortured mind apart! While Guts struggles to hold his own against his inner demons, monsters of a very different sort rally in Windham as the Kushan Emperor, Ganishka, and the newly reborn Griffith rally their forces in a head-to-head struggle for control of all of Midland. But when the dust finally settles, there may be little left of the kingdom to claim!',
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
    101,
    'Berserk: Volume 28',
    'Kentaro Miura',
    'Dark Fantasy, Epic Fantasy, Sword and Sorcery',
    'Guts, the Black Swordsman, and his companions have finally arrived at the sea, where they discover a mysterious child who seems to share a special bond with Guts and his former lover, the now-mad Casca. The troupe''s brief respite at the shore offers moments for quiet introspection and deeper bonding, but such peace is always short lived where Guts is involved, and Guts must once again don the demonic Berserker Armor to take on a force of bloodthirsty beasts emerging from the once-peaceful surf, possessed by the accursed sorcery of a powerful Kushan enchanter! And who knows what will happen when internal strife pushes a member of Guts''s band unknowingly into the comforting companionship of an enemy!',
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
    101,
    'Berserk: Volume 29',
    'Kentaro Miura',
    'Dark Fantasy, Epic Fantasy, Sword and Sorcery',
    'Guts, the Black Swordsman, and his companions have finally broken free of the monster-infested wilderness and arrived at the port city of Vritannis. But the band finds out all too quickly that humans can be just as monstrous as the nightmarish creatures and apostles they battled in the forest. As Schierke and Isidro face off against pirate slavers, Farnese''s power-hungry family tries to force her once again under the yoke of their political ambitions. The group''s only hope is to find a ship out of the city, but even if they manage to secure a vessel, will everyone be free to leave?',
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
    101,
    'Berserk: Volume 30',
    'Kentaro Miura',
    'Dark Fantasy, Epic Fantasy, Sword and Sorcery',
    'Thanks to Lady Farnese''s selfless sacrifice, Guts, the Black Swordsman, and the rest of his companions are free to carry on their journey aboard the ship of Farnese''s brother, Magnifico — that is, if they''re willing to leave Farnese behind. But having to choose between their mission and their loyalties might not be a problem for long if the Kushan emperor and his legion of monstrous minions have their way. With a host of Kushan forces descending on Vritannis, there might not be much left of Farnese''s family — or any of the citizenry — to worry about!',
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
    101,
    'Berserk: Volume 31',
    'Kentaro Miura',
    'Dark Fantasy, Epic Fantasy, Sword and Sorcery',
    'Escaping the port city of Vritannis is no easy task, for even the finest ship is useless if it can''t be reached, and a horde of Kushan monsters stalks the city''s docks. Led by a powerful necromancer who has mastered both the elements and the monsters of the deep, this hideous brigade may be too much for Guts the Black Swordsman and his companions to handle, even if Guts and Schierke are able to join forces and control the awful wrath of the Berserker armor. And will it even matter, if the Kushan emperor makes Guts an offer he can''t refuse?',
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
    101,
    'Berserk: Volume 32',
    'Kentaro Miura',
    'Dark Fantasy, Epic Fantasy, Sword and Sorcery',
    'Guts, the Black Swordsman, joins forces with a most unlikely ally, the fiendish Nosferatu Zodd, in a desperate attempt to defeat the Kushan emperor''s malevolent astral form. But Griffith, Guts'' former commander and friend reborn as a demonic lord of the Godhand, has plans of his own for the emperor, and for Midland itself. Guts and his companions'' only hope is to reach the promised safety of the elf Puck''s homeland, Elfhelm, but if Griffith and the emperor turn their attention back to this motley band of travelers, there may be nowhere left for Guts and crew to hide!',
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
    101,
    'Berserk: Volume 33',
    'Kentaro Miura',
    'Dark Fantasy, Epic Fantasy, Sword and Sorcery',
    'Guts the Black Swordsman and his companions brave the open sea, hoping to reach Puck''s homeland, Elfhelm, and its powerful elven king, who might be able to restore the sanity of Guts'' former lover, Casca. But seeking out a sanctuary for Casca means that Guts must postpone his hunt for his ex-friend and leader, Griffith, who has been reborn as a demon lord hell-bent on conquest. The winds of change blow fast and hard across the war-torn lands of the Holy See, and if Guts waits too long to exact his vengeance, Griffith might attain his murderous goals before Guts can return to Midland to stop him!',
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
    101,
    'Berserk: Volume 34',
    'Kentaro Miura',
    'Dark Fantasy, Epic Fantasy, Sword and Sorcery',
    'Faced with the Kushan emperor''s horrific new form and the bloody swath of destruction and spawning demons he leaves in his wake with every step, the soldiers in Griffith''s new Band of the Hawk must assume their true unholy forms to battle the emperor, revealing their true faces to the citizens of Midland. How will these tormented refugees react when they discover that their would-be rescuers are as monstrous as their enemies? And could this titanic confrontation threaten to unleash even greater horrors upon the human world?',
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
    101,
    'Berserk: Volume 35',
    'Kentaro Miura',
    'Dark Fantasy, Epic Fantasy, Sword and Sorcery',
    'After a hellish battle against ravenous sea monsters, Guts the Black Swordsman and his companions are forced to seek refuge on a small island so that their ship can be repaired.

	But this island is not the safe haven they’d hoped for — it’s a sinister place rife with dark energy, watched over by an ancient, vengeful god. And with a full moon on the rise, that god’s power is about to be unleashed...',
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
    101,
    'Berserk: Volume 36',
    'Kentaro Miura',
    'Dark Fantasy, Epic Fantasy, Sword and Sorcery',
    'What Guts the Black Swordsman and his companions had seen as an island refuge for monstrous sea creatures and the ghost ship of the demonic Bonebeard is, in fact, the very lair of the malefic sea god that controls them. With no avenue of escape, Guts must once again don the Berserker armor to give his company any chance of survival. But without the protective influence of the sorceress Schierke, Guts risks being forever lost within the cursed armor and becoming an even greater threat to his comrades!',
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
    101,
    'Berserk: Volume 37',
    'Kentaro Miura',
    'Dark Fantasy, Epic Fantasy, Sword and Sorcery',
    'Guts the Black Swordsman has again donned the accursed Berserker armor, and he’ll need all its unholy power to battle the titanic Sea God — from the inside! As the creature takes on an army of beautiful merrow, Guts plunges deep within the God to find its sole vulnerability and pierce its living heart. But even if he can manage this impossible task deep within the leviathan, how will Guts get back out?',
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
    101,
    'Berserk: Volume 38',
    'Kentaro Miura',
    'Dark Fantasy, Epic Fantasy, Sword and Sorcery',
    'Guts the Black Swordsman and company reach the isle of Skellig in hopes that Elven magic can cure the afflicted Casca, but the cure could come at a deadly cost. Meanwhile, Guts’ Band of the Hawk comrade Rickert journeys to the city of Falconia, the seat of power for Griffith, the resurrected former Hawks commander. But the glittering towers of Falconia cast the darkest of shadows, and a legion of demonic monstrosities dwell in the darkness!',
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
    101,
    'Berserk: Volume 39',
    'Kentaro Miura',
    'Dark Fantasy, Epic Fantasy, Sword and Sorcery',
    'To cure the afflicted Casca, Guts and company battle Elf Island''s magical defenses and finally reach Elfhelm, where the elven ruler opens the Corridor of Dreams, projecting Schierke and Farnese into the forbidding wasteland of Casca''s mind. But horrors lurk there, some more foul than any in the material world!',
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
    101,
    'Berserk: Volume 40',
    'Kentaro Miura',
    'Dark Fantasy, Epic Fantasy, Sword and Sorcery',
    'Deep within the nightmare realm of Casca''s dreams, Schierke and Farnese battle endless horrors to reach the dark secret that has imprisoned Casca''s mind for so long.

	But the dreamworld dangers are no mere phantasms of the unconscious--they are a lethal reality to the intruders from the material world!',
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
    101,
    'Berserk: Volume 41',
    'Kentaro Miura',
    'Dark Fantasy, Epic Fantasy, Sword and Sorcery',
    'Though Casca has at last been released from the prison of her own mind, she cannot escape the reminders of the terrors she has experienced. And nothing triggers the return of these harrowing memories than Guts the Black Swordsman, who faced those same horrors in his relentless quest to bring Casca to a place where she might be healed. But the reappearance of a strange, mute boy could well be the key to bringing peace to Casca’s troubled soul.',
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
    102,
    'Attack on Titan: Volume 1',
	'Hajime Isayama',
	'Action, Dark Fantasy, Science Fiction',
	'In this post-apocalytpic sci-fi story, humanity has been devastated by the bizarre, giant humanoids known as the Titans. Little is known about where they came from or why they are bent on consuming mankind. Seemingly unintelligent, they have roamed the world for years, killing everyone they see. For the past century, what''s left of man has hidden in a giant, three-walled city. People believe their 100-meter-high walls will protect them from the Titans, but the sudden appearance of an immense Titan is about to change everything.',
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
    102,
    'Attack on Titan: Volume 2',
	'Hajime Isayama',
	'Action, Dark Fantasy, Science Fiction',
	'BIRTH OF A MONSTER The Colossal Titan has breached humanity''s first line of defense, Wall Maria. Mikasa, the 104th Training Corps'' ace and Eren''s best friend, may be the only one capable of defeating them, but beneath her calm exterior lurks a dark past. When all looks lost, a new Titan appears and begins to slaughter its fellow Titans. Could this new monster be a blessing in disguise, or is the truth something much more sinister? This volume of Attack on Titan includes special extras after the story!',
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
    102,
    'Attack on Titan: Volume 3',
	'Hajime Isayama',
	'Action, Dark Fantasy, Science Fiction',
	'The last thing Eren remembers before blacking out, a Titan had bitten off his arm and leg and was getting ready to eat him alive. Much to his surprise he wakes up without a scratch on him, with a crowd of angry soldiers screaming for his blood. What strange new power has he awakened, and what will happen when the boy devoted to destroying the Titans becomes one himself?',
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
    102,
    'Attack on Titan: Volume 4',
	'Hajime Isayama',
	'Action, Dark Fantasy, Science Fiction',
	'HUMANITY PUSHES BACK! The Survey Corps develop a risky gambit have Eren in Titan form attempt to repair Wall Rose, reclaiming human territory from the monsters for the first time in a century. But Titan Eren''s selfcontrol is far from perfect, and when he goes on a rampage, not even Armin can stop him! With the survival of humanity on his massive shoulders, will Eren be able to return to his senses, or will he lose himself forever?',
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
    102,
    'Attack on Titan: Volume 5',
	'Hajime Isayama',
	'Action, Dark Fantasy, Science Fiction',
	'CAN YOU GO HOME AGAIN? Thanks to Eren, humanity has taken the town of Trost back from the Titans. Exhausted, Eren falls into a coma for three days – and wakes in shackles, staring at Erwin Smith, leader of the Survey Corps. Certain that Eren’s father’s research holds the key to the mystery of the Titans’ rise, Smith wants an expedition to retrieve it from the house where Eren grew up. But that’s deep in Titan territory, and to get there Eren will need to master a power he still doesn’t fully understand…',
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
    102,
    'Attack on Titan: Volume 6',
	'Hajime Isayama',
	'Action, Dark Fantasy, Science Fiction',
	'TITAN ON THE HUNT! On the way to Eren’s home, deep in Titan territory, the Survey Corps ranks are broken by a charge led by a female Titan! But this Abnormal is different – she kills not to eat but to protect herself, and she seems to be looking for someone. Armin comes to a shocking conclusion: She’s a human in a Titan’s body, just like Eren!',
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
    102,
    'Attack on Titan: Volume 7',
	'Hajime Isayama',
	'Action, Dark Fantasy, Science Fiction',
	'TURNING ON THEIR OWN The Survey Corps sets a cunning trap to capture the mysterious Abnormal Titan that broke through their ranks. As Arwin tries to determine the grotesque creature''s identity and purpose, scouts report Titans closing in on all sides! But they don''t seem to be after the humans instead they''re targeting the Titan!',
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
    102,
    'Attack on Titan: Volume 8',
	'Hajime Isayama',
	'Action, Dark Fantasy, Science Fiction',
	'BLOOD ON HIS HANDS! The expedition outside the wall was Eren''s chance to prove himself. But it failed, and the female Titan is free once more! With his squad dead, Eren faces a royal summons. Will Mikasa and Armin have to betray their king to save their friend? And can they discover the female Titan''s identity before she kills again?',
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
    102,
    'Attack on Titan: Volume 9',
	'Hajime Isayama',
	'Action, Dark Fantasy, Science Fiction',
	'HUMANITY''S WORST NIGHTMARE! Eren is still resting from his brutal fight with the female Titan, when word reaches the interior that the impossible has happened: Wall Rose itself has been breached, and Titans are pouring through the gap! The emergency casts new urgency over Armin and Hange''s questions about how the walls were built, and what humanity can do to restore them... ? ',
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
    102,
    'Attack on Titan: Volume 10',
	'Hajime Isayama',
	'Action, Dark Fantasy, Science Fiction',
	'FORTRESS OF BLOOD! With no combat gear and Wall Rose breached, the 104th scrambles to evacuate the villages in the Titans'' path. On their way to the safety of Wall Sheena, they decide to spend the night in Utgard Castle. But their sanctuary becomes a slaughterhouse when they discover that, for some reason, these Titans attack at night!',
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
    102,
    'Attack on Titan: Volume 11',
	'Hajime Isayama',
	'Action, Dark Fantasy, Science Fiction',
	'DO YOU THINK THIS WORLD HAS A FUTURE? Thanks to Eren''s timely arrival, the 104th has managed to turn the tide at Wall Rose. But this momentary victory forces two more traitors into a corner - and the identity of the Titans who have been destroying the walls is revealed! What can Eren do against the two most dangerous monsters humanity has ever faced?',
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
    102,
    'Attack on Titan: Volume 12',
	'Hajime Isayama',
	'Action, Dark Fantasy, Science Fiction',
	'THE CHASE IS ON! Erwin and the Survey Corps desperately mount a rescue operation to take Eren back from the Colossus Titan and Armored Titan. But without the numbers to form up properly outside the walls, how can the humans catch up before they''re all slaughtered? Just whose side is Ymir on? And will Eren ever see his friends again?',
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
    102,
    'Attack on Titan: Volume 13',
	'Hajime Isayama',
	'Action, Dark Fantasy, Science Fiction',
	'NO SAFE PLACE LEFT! At great cost to the Garrison and the Survey Corps, Commander Erwin has managed to recover Eren from the Titans who tried to carry him off. But during the battle, Eren manifested yet another power he doesn''t understand. As Eren and Krista find new enemies, the Survey Corps faces threats from both inside and outside the walls. And what will happen to Ymir, now that she has decided to make herself the Titans'' prize?',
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
    102,
    'Attack on Titan: Volume 14',
	'Hajime Isayama',
	'Action, Dark Fantasy, Science Fiction',
	'ERWIN’S GREATEST GAMBLE! Commander Erwin has finally come to a decision: Putting their own wealth and position ahead of the survival of humanity, the royal government is no longer fit to lead. To execute their leader’s most audacious plan yet, Eren and Krista will have to put themselves in peril yet again, and Armin, Mikasa, and the rest of the Survey Corps will have to turn from humanity’s guardians into traitors. If they fail this time, they’ll face not a Titan’s gaping mouth, but the gallows…',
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
    102,
    'Attack on Titan: Volume 15',
	'Hajime Isayama',
	'Action, Dark Fantasy, Science Fiction',
	'FUGITIVES AND PRISONERS! Hange’s interrogation of a Military Police squad has revealed that Krista (a.k.a. Historia Reiss) is the true heir to the throne. The Corps quickly moves to enthrone her as queen, but a homicidal MP leads a squad that abducts Eren and Krista and throws the Corps into disarray. With Erwin arrested and the Survey Corps on the edge of dissolution, are Levi and Hange finally out of options?',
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
    102,
    'Attack on Titan: Volume 16',
	'Hajime Isayama',
	'Action, Dark Fantasy, Science Fiction',
	'WHAT WAS HIS FATHER''S SIN? Captured by Rod Reiss, the rightful king, Krista and Eren finally have their memories back. What exactly happened to Eren, and what was the crime his father committed? Meanwhile, the Survey Corps desperately hunts for Eren, while at the same time seeking to legitimize their military coup. As the situation inside the walls comes to a head, the mysteries of the world of the Titans seem on the cusp of being solved at last!',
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
    102,
    'Attack on Titan: Volume 17',
	'Hajime Isayama',
	'Action, Dark Fantasy, Science Fiction',
	'ESCAPE FROM KING TITAN! Thanks to Rod Reiss, Eren finally knows the terrible truth behind how he acquired his Titan powers, and the depth of his father''s crimes. The king orders his daughter Historia to kill Eren and restore the power of the Titans to its rightful place, but she chooses her own selfish path: survival. As the cavern crumbles around the Survey Corps, Eren must make another last-minute decision, with the lives of all his friends in the balance.',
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
    102,
    'Attack on Titan: Volume 18',
	'Hajime Isayama',
	'Action, Dark Fantasy, Science Fiction',
	'AVE MARIA! The Survey Corps has overthrown the Royal Government and swept away the tyranny of the king. The next step: Move to retake Wall Maria, with the help of a newly-discovered metallic ore and Eren''s miraculous Titan hardening powers. But as humanity pulls together, its enemies also unite beyond the Walls... now that the Beast Titan has joined Reiner and Bertolt, what havoc will they wreak?',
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
    102,
    'Attack on Titan: Volume 19',
	'Hajime Isayama',
	'Action, Dark Fantasy, Science Fiction',
	'CAGE MATCH! The Survey Corps is engaged in a desperate, final battle to retake Wall Maria and defeat the Titans once and for all. Eren must use his new powers to seal the holes created five years ago in the Shiganshina District gates, not to mention to finally reach the basement of his old home and find what secrets lie hidden there. But the most difficult part of the operation will be surviving whatever clever traps the Colossus Titan, Armored Titan, and Beast Titan have prepared for them! Now that Erwin is gambling with every last human life, who will triumph?',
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
    102,
    'Attack on Titan: Volume 20',
	'Hajime Isayama',
	'Action, Dark Fantasy, Science Fiction',
	'FACING ANNIHILATION! The Survey Corps''s quest for the truth of the world inside the Walls has brought them back to Titan-infested Shiganshina District, a mere stone''s throw from Eren''s childhood home. They have come to execute Erwin''s final gambit, reclaiming Wall Maria and the secrets of humanity''s past. But the Colossus Titan, the Armored Titan, and the Beast Titan have been waiting for them, and saving humanity will require the most difficult sacrifice the Corps has ever had to make...',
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
    102,
    'Attack on Titan: Volume 21',
	'Hajime Isayama',
	'Action, Dark Fantasy, Science Fiction',
	'Locked in desperate battle with the man-eating Titans, the Survey Corps gets closer than ever before to Eren''s basement and unlocking the mysteries of their walled world. But to get there, they will have to make a terrible choice with life-altering consequences for every surviving human soldier...',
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
    102,
    'Attack on Titan: Volume 22',
	'Hajime Isayama',
	'Action, Dark Fantasy, Science Fiction',
	'PYRRHIC VICTORY! Despite losing countless lives in the battle against the Titans, what’s left of the Survey Corps arrives at the doorstep of Eren’s family home. There, in the basement, they find three notebooks that explain at last the origins of their walled world. In the notebooks, Eren’s father recounts a strange childhood and an even darker history: 1,800 years ago, one woman obtained the power of the Titans, provoking a racial conflict that ripped humanity apart. The Survey Corps realizes that they have been fumbling around in the dark…but what will they do now that they know the horrific truth?',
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
    102,
    'Attack on Titan: Volume 23',
	'Hajime Isayama',
	'Action, Dark Fantasy, Science Fiction',
	'THE DREAM OF FREEDOM DIES! The truth revealed through the memories in Grisha''s journals shakes all of Eren''s deepest beliefs. There is no rugged but free land beyond the Walls--there is a whole other world, equally full of oppression and war. Suddenly, the ambitions that have animated the Survey Corps for generations seem small and naïve. What is there left to fight for?',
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
    102,
    'Attack on Titan: Volume 24',
	'Hajime Isayama',
	'Action, Dark Fantasy, Science Fiction',
	'IT CATCHES UP TO YOU! The world outside the Walls is vaster than Eren and his comrades could have ever imagined. Just beyond the shores of Paradis lies the country of Marley, home to Eren''s mortal enemy Reiner. He may have returned home, hoping to consign "the Armor" to his past, but some things can''t be so easily forgotten, and Reiner is about to be confronted by a certain someone he turned his back on...',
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
    102,
    'Attack on Titan: Volume 25',
	'Hajime Isayama',
	'Action, Dark Fantasy, Science Fiction',
	'GIRDING FOR BATTLE! Eren and everyone he has ever known have lived on the island of Paradis. For many years, the Marleyans have been threatening Paradis in an attempt to monopolize the power of the Titans and keep the world trembling before their military might. In an effort to prove their worth and cement their truth, the Marleyans prepare for the ultimate declaration of war on Paradis. But when the time for deliverance comes, neither side is equipped for the shocking drama that unfolds.',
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
    102,
    'Attack on Titan: Volume 26',
	'Hajime Isayama',
	'Action, Dark Fantasy, Science Fiction',
	'CLASH OF THE ELDIANS! The deadly pageant directed by and starring Willy Tybur clearly illustrates the threat posed by the island of Paradis, as the dangerous rebel Eren Yeager mows down civilians and deals a massive blow to the Marleyan army. Meanwhile, the Eldian soldiers including Mikasa, Connie, and Sasha sow chaos in the city and disrupt military communications. But the battle between Eren and the War Hammer Titan isn''t over, and it''s about to draw in the full might of this land''s warriors...',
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
    102,
    'Attack on Titan: Volume 27',
	'Hajime Isayama',
	'Action, Dark Fantasy, Science Fiction',
	'MINUTES TO MIDNIGHT! Eren has infiltrated Marley territory and dealt the empire a devastating blow. But the real goal of the mission was always to get Zeke back to Paradis Island in secrecy. Now that this Titan heir of royal blood is inside the Walls, the island''s military government has its "earth-rumbling" weapon of mass destruction. But has this supposed deterrent actually started a countdown to total world war?',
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
    102,
    'Attack on Titan: Volume 28',
	'Hajime Isayama',
	'Action, Dark Fantasy, Science Fiction',
	'RUTHLESS SAVIOR! After years as a lonely double agent, Zeke finally returns to the good graces of his home island of Paradis. Still, the Survey Corps refuses to let him meet Eren--the other ingredient in the earth-shaking weapon-- for fear the explosive duo will be impossible to control. Meanwhile, the public responds badly to the military''s open distrust of their hero Eren, and the detention of the Marleyan volunteers spurs an uprising. Amid the turmoil, Eren takes matters into his own hands...',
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
    102,
    'Attack on Titan: Volume 29',
	'Hajime Isayama',
	'Action, Dark Fantasy, Science Fiction',
	'WITHIN THE HOLLOW CROWN! As a Marleyan invasion dangles like a guillotine blade over the island of Paradis, allies have become enemies, and former friends are at each other''s throats. The Yeagerists are in all-out revolt, fighting to dismantle military rule before the potential for world war explodes into certain doom. Meanwhile, deep in the forest, the sides'' most ruthless, fanatical killers are locked in single combat, but triumph is elusive where Titans are involved...',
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
    102,
    'Attack on Titan: Volume 30',
	'Hajime Isayama',
	'Action, Dark Fantasy, Science Fiction',
	'ONLY HUMAN! To activate the true power of the Founding Titan that courses through his veins, Eren must make contact with Zeke, a Titan of royal blood. Though Zeke has escaped Levi and the Survey Corps, he''s made little headway before the Marleyan military and its Titan warriors attack. Eren pummels his way through the Marleyan trap and past his former friends, but as the battle rages, he stumbles into a situation far beyond what his brother could have planned.',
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
    102,
    'Attack on Titan: Volume 31',
	'Hajime Isayama',
	'Action, Dark Fantasy, Science Fiction',
	'ADVANCE OF THE TITANS! After breaking through a stronghold of old friends and enemies, Zeke hands down his plan for the Eldians to Eren. But what Eren was plotting with his rumbling powers leaves his brother in the dust, betrayed and alone once more. Now, with some help from Ymir, a parade of massive Titans are roused from their centuries-long slumber, breaking free of the Walls to answer their founder''s call. Where the march leads, only Eren knows...',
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
    102,
    'Attack on Titan: Volume 32',
	'Hajime Isayama',
	'Action, Dark Fantasy, Science Fiction',
	'THE DAWN OF MAN! Determined to protect his beloved home of Paradis, Eren uses the Founding Titan''s power in an attempt to wipe out the rest of humanity. As the droves of Titans press on, Eren, long unrecognizable as a friend, a brother, a savior, has become indiscernible from a devil... Now, Mikasa, Armin, and the surviving members of the Survey Corps must band together with their sworn enemies--Marleyan soldiers and 104th defectors--to save the world.',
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
    102,
    'Attack on Titan: Volume 33',
	'Hajime Isayama',
	'Action, Dark Fantasy, Science Fiction',
	'MARCHING ONWARD! Once hailed as humanity’s greatest hope, Eren has since become unrecognizable. With the Attack Titan now morphed into a grotesque, colossal skeleton of its former self, Eren continues to control the wave of Titans laying waste to the world, extinguishing countless homes, towns, and lives in their wake. In order to salvage what’s left of humanity, Mikasa, Armin, and the Survey Corps decide to confront Eren head-on. But to stop the Rumbling, they’ll have to dedicate much more than their hearts...',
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
    102,
    'Attack on Titan: Volume 34',
	'Hajime Isayama',
	'Action, Dark Fantasy, Science Fiction',
	'FREEDOM… Eren’s titanic Rumbling claims thousands of lives beyond the walls of Paradis, and the boy who once lived in fear of the Titans becomes the world’s most feared man. Determined to stop the destruction wrought by their childhood friend, Armin, Mikasa, and their surviving comrades reach the Attack Titan and decide to face him head on in an ultimate showdown. Will humanity ﬁnally be set free from the cycle of fear, oppression, and destruction, or will the Titans outlive their victims?',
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
    103,
    'One-Punch Man, Vol. 1',
	'ONE',
	'Action, Comedy, Superhero',
	'Every time a promising villain appears, Saitama beats the snot out of ’em with one punch! Can he finally find an opponent who can go toe-to-toe with him and give his life some meaning? Or is he doomed to a life of superpowered boredom?',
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
    103,
    'One-Punch Man, Vol. 2',
	'ONE',
	'Action, Comedy, Superhero',
	'Saitama’s easily taken out a number of monsters, including a crabby creature, a malicious mosquito girl and a muscly meathead. But his humdrum life takes a drastic turn when he meets Genos—a cyborg who wants to uncover the secret behind his strength!',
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
    103,
    'One-Punch Man, Vol. 3',
	'ONE',
	'Action, Comedy, Superhero',
	'For three years, Saitama has defeated countless monsters, but no one knows about him... That’s because he isn’t in the Hero Association’s registry! Together with Genos, Saitama decides to take the Hero Association’s test! But can they pass?!',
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
    103,
    'One-Punch Man, Vol. 4',
	'ONE',
	'Action, Comedy, Superhero',
	'Saitama is now a certified hero! And with that title comes great responsibility—he’s required to perform one heroic deed per week. While Saitama makes the rounds to meet his quota, an incoming threat from outer space is screeching toward Earth...',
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
    103,
    'One-Punch Man, Vol. 5',
	'ONE',
	'Action, Comedy, Superhero',
	'To stop a Demon-level crisis, Saitama and company head toward the action. However, even Class-S heroes prove to be no match for the Deep Sea King! In order to protect the good citizens, our heroes will need to summon all of their courage and confront this threat!',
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
    103,
    'One-Punch Man, Vol. 6',
	'ONE',
	'Action, Comedy, Superhero',
	'An emergency summons gathers Class S heroes at headquarters...and Saitama tags along. There, they learn that the great seer Shibabawa left the following prophecy: “The Earth is in danger!” What in the world is going to happen?!',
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
    103,
    'One-Punch Man, Vol. 7',
	'ONE',
	'Action, Comedy, Superhero',
	'When aliens invade Earth, a group of Class-S heroes finally finds a way to fight back and go on the offensive. Inside the enemy mother ship, Saitama fights Boros. Faced with the alien’s frightful power, he decides to get serious! What is the Earth’s fate?!',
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
    103,
    'One-Punch Man, Vol. 8',
	'ONE',
	'Action, Comedy, Superhero',
	'Class-S hero King is known as the strongest man on earth. Even monsters fear him. But when a mysterious organization sends an assassin after him, the shocking truth about King is revealed!',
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
    103,
    'One-Punch Man, Vol. 9',
	'ONE',
	'Action, Comedy, Superhero',
	'Time bomb Garo, a monster admirer, finally explodes, attacking the Hero Association! Meanwhile, Miss Blizzard visits Saitama at his apartment. Because of his lower rank, she plans to make him one of her subordinates, but...',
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
    103,
    'One-Punch Man, Vol. 10',
	'ONE',
	'Action, Comedy, Superhero',
	'Hero hunter Gato intensifies his onslaught, so of course Saitama decides now is the perfect time to join a combat tournament. Meanwhile, Class-S hero Metal Bat takes an assignment guarding a Hero Association executive and his son, and before long trouble appears!',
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
    103,
    'One-Punch Man, Vol. 11',
	'ONE',
	'Action, Comedy, Superhero',
	'Life gets pretty boring when you beat the snot out of every villain with just one punch. Nothing about Saitama passes the eyeball test when it comes to superheroes, from his lifeless expression to his bald head to his unimpressive physique. However, this average-looking guy has a not-so-average problem#x;he just can''t seem to find an opponent strong enough to take on!',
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
    103,
    'One-Punch Man, Vol. 12',
	'ONE',
	'Action, Comedy, Superhero',
	'At the martial arts tournament, Suiryu of the Dark Body Art shows promise with his outstanding strength. But outside the stadium, a large number of monsters are pushing the heroes, even Genos, to their limits! Inside, unaware, Saitama approaches his match against Bakuzan!',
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
    103,
    'One-Punch Man, Vol. 13',
	'ONE',
	'Action, Comedy, Superhero',
	'The Class-A heroes struggle in their fight against the giant monster Multieyed Octopus. Wait, is that Class-S hero Flashy Flash joining the fight?! Unfazed, the Monster Association continues ramping up its attacks, but its goal remains a mystery. Meanwhile, the martial arts tournament reaches the semifinals!',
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
    103,
    'One-Punch Man, Vol. 14',
	'ONE',
	'Action, Comedy, Superhero',
	'The monster Goketsu appears at the martial arts tournament, and in an attempt to turn its participants into monsters, he gives them monster cells. Tournament champ Suiryu fights the newly monsterized fighters one after another, until a certain hero rushes to his side to help!',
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
    103,
    'One-Punch Man, Vol. 15',
	'ONE',
	'Action, Comedy, Superhero',
	'Despite just finishing a martial arts tournament and immediately dealing with the Monster Association invasion, Saitama still proves to be so incredibly strong that he feels empty inside. King lectures him on how to live like a hero, but it doesn’t help. Meanwhile, servants of the Monster Association close in on Speed-o’-Sound Sonic!',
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
    103,
    'One-Punch Man, Vol. 16',
	'ONE',
	'Action, Comedy, Superhero',
	'Surrounded by heroes, Garo finds himself in a tight spot. But despite the great numbers, he defeats the heroes one by one with his unmatched strength before Genos comes rushing in! Meanwhile, Saitama is reaching the height of irritation in his own battle...with King?!',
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
    103,
    'One-Punch Man, Vol. 17',
	'ONE',
	'Action, Comedy, Superhero',
	'The hero hunter is near death when the Monster Association attempts to steal him away, unleashing Centichoro in the process. Bang and company face it head-on before Genos boldly enters the fray!',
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
    103,
    'One-Punch Man, Vol. 18',
	'ONE',
	'Action, Comedy, Superhero',
	'Garo has just left the Monster Association’s hideout when he crosses paths with Saitama, who’s in quite a pickle, but Saitama still doesn''t know Garo is the Hero Hunter. Later, King the Ripper can no longer hold back his murderous urges and confronts Garo himself!',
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
    103,
    'One-Punch Man, Vol. 19',
	'ONE',
	'Action, Comedy, Superhero',
	'The Monster Association has kidnapped Tareo, the boy who admires Garo, and now Garo finds himself plunging headfirst and alone into the heart of the Monster Association’s hideout. Meanwhile, the Hero Association pushes forward with its operation to rescue Waganma, while Genos and the others are living it up enjoying hot pot at Saitama’s place!',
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
    103,
    'One-Punch Man, Vol. 20',
	'ONE',
	'Action, Comedy, Superhero',
	'Immediately before the big Monster Association battle, the Class-S heroes hold a strategy meeting. Unfortunately, they just aren’t in sync, and when Amai Mask barges in, the situation only gets worse. Thankfully, King appears just in time to boost their morale—and it’s a good thing, too, because suddenly the big monster battle begins!',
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
    103,
    'One-Punch Man, Vol. 21',
	'ONE',
	'Action, Comedy, Superhero',
	'Immediately before the big Monster Association battle, the Class-S heroes hold a strategy meeting. Unfortunately, they just aren’t in sync, and when Amai Mask barges in, the situation only gets worse. Thankfully, King appears just in time to boost their morale—and it’s a good thing, too, because the big monster battle begins!',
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
    103,
    'One-Punch Man, Vol. 22',
	'ONE',
	'Action, Comedy, Superhero',
	'Child Emperor uses his trump card, the robotic Brave Giant, to fight against the reincarnated Phoenix Man. However, his enemy easily counters this last-ditch attempt, brushing Brave Giant off as a mere toy. When Phoenix Man then evolves into an even stronger monster, Child Emperor’s conviction is shaken. Does this spell the end for the clever child hero?',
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
    103,
    'One-Punch Man, Vol. 23',
	'ONE',
	'Action, Comedy, Superhero',
	'Narinki’s private force is now free from Super S’s control. Bushi Drill, Okama Itachi and Iaian plot their escape, but threat level Demon monster Malong Hair appears before they can flee, and a fierce fight breaks out. Elsewhere, their master Atomic Samurai encounters a creepy opponent!',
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
    103,
    'One-Punch Man, Vol. 24',
	'ONE',
	'Action, Comedy, Superhero',
	'The dangerous monster that can’t be cut, Evil Mineral Water, confronts Bushi Drill, Okama Itachi, and Iaian. Meanwhile, Saitama runs into the giant demonic dog Pochi, and Terrible Tornado launches into an epic supernatural battle against Gyoro-Gyoro!',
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
    103,
    'One-Punch Man, Vol. 25',
	'ONE',
	'Action, Comedy, Superhero',
	'In an underground labyrinth, Puri-Puri Prisoner encounters Garo, who is now stronger than ever! Meanwhile, Saitama teams up with the hero Flash while both are lost underground. On the surface, Nyaan toys with Class-A heroes until Drive Knight appears!',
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
    103,
    'One-Punch Man, Vol. 26',
	'ONE',
	'Action, Comedy, Superhero',
	'As the fight against the Monster Association big shots heats up, Class-S heroes find themselves locked in a desperate struggle, but Tornado is closing in on Gyoro-Gyoro’s main body! Meanwhile, Blackluster confronts Garo, while Saitama wanders the labyrinth where the Monster Association is hiding out.',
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
    103,
    'One-Punch Man, Vol. 27',
	'ONE',
	'Action, Comedy, Superhero',
	'Psychos intends to fuse with Orochi, the Monster King, which would give them immense power against Tornado. Superalloy confronts Garo and experiences fear of his opponent’s strength... Meanwhile, Saitama gets caught up in a cave-in in the Monster Association’s underground labyrinth!',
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
    103,
    'One-Punch Man, Vol. 28',
	'ONE',
	'Action, Comedy, Superhero',
	'Psychos and Tornado’s psychic battle rages on! With Genos’s help, Tornado succeeds in rescuing the scattered heroes from their fight against the monsters, allowing her to unleash a devastating attack that warps the city. Although the outlook appears grim, a group of S-class heroes finds the inspiration to turn the tide of battle!',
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
    103,
    'One-Punch Man, Vol. 29',
	'ONE',
	'Action, Comedy, Superhero',
	'S-class hero Blast suddenly appears before Saitama and Flash in search of a mysterious box! But what is it about the box that has the association’s top hero chasing after it? Meanwhile, heroes are in a fierce battle with Monster Association executives when Genos’s power core becomes unstable!',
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
    103,
    'One-Punch Man, Vol. 30',
	'ONE',
	'Action, Comedy, Superhero',
	'In the deadly battle with the Monster Association, the heroes are all getting seriously injured. And to make matters worse, Garo appears as a monster! However, Bang is there to face him down. Who’ll have the upper hand in this master-pupil showdown?!',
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
    104,
    'Chainsaw Man, Vol. 1: Dog And Chainsaw',
	'Tatsuki Fujimoto',
	'Action, Comedy Horror, Dark Fantasy',
	'Denji’s a poor young man who’ll do anything for money, even hunting down devils with his pet devil Pochita. He’s a simple man with simple dreams, drowning under a mountain of debt. But his sad life gets turned upside down one day when he’s betrayed by someone he trusts. Now with the power of a devil inside him, Denji’s become a whole new man—Chainsaw Man!',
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
    104,
    'Chainsaw Man, Vol. 2: CHAINSAW Vs. BAT',
	'Tatsuki Fujimoto',
	'Action, Comedy Horror, Dark Fantasy',
	'In order to achieve the greatest goal in human history—to touch a boob—Denji will risk everything in a fight against the dangerous Bat Devil. But will getting what he wants actually make him happy...?',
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
    104,
    'Chainsaw Man, Vol. 3: Kill Denji',
	'Tatsuki Fujimoto',
	'Action, Comedy Horror, Dark Fantasy',
	'A mysterious devil is demanding Denji’s heart! But will the devil hunters from Division 4 agree to this deal to save themselves? Or will Denji have to do what Denji does best—turn into a chainsaw and carve up everything that gets in his way?!',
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
    104,
    'Chainsaw Man, Vol. 4: The Gun is Mightier',
	'Tatsuki Fujimoto',
	'Action, Comedy Horror, Dark Fantasy',
	'Devil Extermination Special Division 4 is in serious trouble as a devil has sent a whole team of assassins to take Denji’s heart. In order to survive the onslaught, Denji, Power and Aki will have to get stronger. But is Denji smart enough to learn how to control his devil powers? Can you can teach an old chainsaw-dog-devil new tricks?',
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
    104,
    'Chainsaw Man, Vol. 5: Minor',
	'Tatsuki Fujimoto',
	'Action, Comedy Horror, Dark Fantasy',
	'It’s Chainsaw vs. Sword as the bloody battle for Denji’s heart heats up. Denji is going to have to pull out all the stops against this crafty opponent. And when the dust settles, how will Special Division 4 move on from their losses?',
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
    104,
    'Chainsaw Man, Vol. 6: BOOM BOOM BOOM',
	'Tatsuki Fujimoto',
	'Action, Comedy Horror, Dark Fantasy',
	'A new girl named Reze has shown up and swept innocent Denji right off his feet. But is Reze exactly what she seems? (Spoiler: Nope!) Is Denji about to find happiness once and for all? (Spoiler: Nope!) Prepare for the storm of all storms when Chainsaw Man looks for true love!',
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
    104,
    'Chainsaw Man, Vol. 7: In a Dream',
	'Tatsuki Fujimoto',
	'Action, Comedy Horror, Dark Fantasy',
	'Denji’s gotten too famous! After a news program broadcasts Chainsaw Man’s heroics, the whole world now wants in on the action! Can Denji’s new protection detail keep him safe from all the talented assassins that have assembled in Japan to take him down?!',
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
    104,
    'Chainsaw Man, Vol. 8: Super Mess',
	'Tatsuki Fujimoto',
	'Action, Comedy Horror, Dark Fantasy',
	'As Quanxi and the members of the Special Division battle it out over Denji, the mysterious Santa Claus makes his move. But things are not as they appear, and nobody will be prepared for the darkness and despair about to be unleashed!',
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
    104,
    'Chainsaw Man, Vol. 9: Bath',
	'Tatsuki Fujimoto',
	'Action, Comedy Horror, Dark Fantasy',
	'With the climactic battle against the Gun Devil close, Aki may be wavering. Has he found something more important to him than revenge? And what is the true meaning behind the vision shown to him by the Future Devil?',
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
    104,
    'Chainsaw Man, Vol. 10: A Dog''s Feelings',
	'Tatsuki Fujimoto',
	'Action, Comedy Horror, Dark Fantasy',
	'Having been forced to kill a friend, Denji finds that his brain has turned to mush from despair. Without the motivation to keep going, he seeks help from Makima. But Makima is not what she appears, and Denji’s pain is only just beginning.',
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
    104,
    'Chainsaw Man, Vol. 11: Go Get ''Em, Chainsaw Man',
	'Tatsuki Fujimoto',
	'Action, Comedy Horror, Dark Fantasy',
	'Chainsaw Man has escaped Makima’s attempts to control him so far, but she now reveals the full extent of her plans. Denji will need the help of his remaining friends if he is to have any chance of defeating Makima in their final confrontation!',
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
    104,
    'Chainsaw Man, Vol. 12: BIRD AND WAR',
	'Tatsuki Fujimoto',
	'Action, Comedy Horror, Dark Fantasy',
	'Meet awkward high school student Asa Mitaka. She may have trouble getting along with her fellow students and the class pet devil chicken, but Asa has something special going for her. And it may lead her right to Chainsaw Man!',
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
    104,
    'Chainsaw Man, Vol. 13: SPOILER',
	'Tatsuki Fujimoto',
	'Action, Comedy Horror, Dark Fantasy',
	'Denji is desperate to tell the world that he’s Chainsaw Man, but is he competent enough to pull off a proper reveal? Meanwhile, Asa has made a friend! But this new friendship may be hiding a dark secret.',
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
    104,
    'Chainsaw Man, Vol. 14: I WANNA SEE PENGUINS!',
	'Tatsuki Fujimoto',
	'Action, Comedy Horror, Dark Fantasy',
	'Asa and Denji are going on a date to the aquarium! Asa just wants to seduce Denji to turn him into a weapon, but Denji might have other ideas. Will they ruin the date with their extreme social awkwardness, or will a surprise attack by a devil be the culprit?',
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
    104,
    'Chainsaw Man, Vol. 15: HORS D''OEUVRE',
	'Tatsuki Fujimoto',
	'Action, Comedy Horror, Dark Fantasy',
	'As a primal fear devil makes its appearance, the world may soon be turned upside down. This devil has the power to drive a wedge between Asa and Yoru—can the two of them manage to work together to avoid becoming a meal for the residents of hell?',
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
    104,
    'Chainsaw Man, Vol. 16: ORDINARY HAPPINESS',
	'Tatsuki Fujimoto',
	'Action, Comedy Horror, Dark Fantasy',
	'To live life as a normal high school student, or to become Chainsaw Man again. Denji is facing the ultimate choice and has no idea what to do. Meanwhile, a mysterious group called the Chainsaw Man Church is gaining power behind the scenes. What exactly are they plotting, and how will Denji fit into their scheme?',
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
    104,
    'Chainsaw Man, Vol. 17: GUNS, NAILS, KATANA',
	'Tatsuki Fujimoto',
	'Action, Comedy Horror, Dark Fantasy',
	'As Public Safety starts to close in on the leaders of the Chainsaw Man Church, the organization’s terrifying true plan will be revealed. Meanwhile, both Asa and Denji will have to make tough decisions when their own lives are on the line!',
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
    105,
    'Sakamoto Days, Vol. 1: The Legendary Hit Man',
	'Yuto Suzuki',
	'Action, Comedy',
	'Time has passed peacefully for Sakamoto since he left the underworld. He’s running a neighborhood store with his lovely wife and child and has gotten a bit...out of shape. But one day a figure from his past pays him a visit with an offer he can’t refuse: return to the assassin world or die!',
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
    105,
    'Sakamoto Days, Vol. 2: Hard-Boiled',
	'Yuto Suzuki',
	'Action, Comedy',
	'Shin faces off with a strange assassin who’s targeting Mr. Sakamoto, but how will he manage against a foe whose thoughts are unreadable? Then, the Sakamoto gang does their best to enjoy a peaceful family outing at the amusement park, only to be rudely interrupted by a pair of menacing assassins. Can Mr. Sakamoto and his buddies take care of them without his family noticing?',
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
    105,
    'Sakamoto Days, Vol. 3: Heisuke Mashimo',
	'Yuto Suzuki',
	'Action, Comedy',
	'Team Sakamoto enters an airsoft tournament organized by the shopping arcade in the hopes of winning the million-yen prize. However, things don’t go as planned and they find themselves teaming up with a not-so-sharp sniper called Heisuke. Meanwhile, some shady characters connected to the secret organization that raised Shin are on their way to Sakamoto’s...',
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
    105,
    'Sakamoto Days, Vol. 4: Quiet on the Train',
	'Yuto Suzuki',
	'Action, Comedy',
	'The race to rescue Lu takes Sakamoto and Shin deep into an underground lab. However, they’re not the only ones there on a mission—the legendary members of the Order are there as well to investigate the mysterious X!',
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
    105,
    'Sakamoto Days, Vol. 5: Death Row Prisoner',
	'Yuto Suzuki',
	'Action, Comedy',
	'The situation is fraught during the casino battle between Sakamoto’s staff and the Chinese triad. Can they protect Lu and get info on the bounty?! To make matters worse, the very worst assassins from overseas are gunning for Sakamoto!',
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
    105,
    'Sakamoto Days, Vol. 6: Bad Luck',
	'Yuto Suzuki',
	'Action, Comedy',
	'Dangerous serial killers clash with the Order and Sakamoto’s crew clash! As the battles rage on, Sakamoto undergoes an unexpected transformation. Meanwhile, the evil mastermind X reveals his true intent, which sends shock waves through the assassin world!',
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
    105,
    'Sakamoto Days, Vol. 7: I Got This',
	'Yuto Suzuki',
	'Action, Comedy',
	'Sakamoto and X finally face off! Although Sakamoto has vowed not to kill, X shakes him up by threatening his family. How will Sakamoto fare when confronted with an enemy who has a bloodthirsty grudge against the JAA?!',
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
    105,
    'Sakamoto Days, Vol. 8: Exam, Stage Three',
	'Yuto Suzuki',
	'Action, Comedy',
	'In the third stage of the JCC transfer test, the participants are divided into multiple teams for a deadly game of “tail tag.” Three applicants, who have skipped the opening stages of the exam because of special endorsements from seasoned assassins, cause a stir with their disturbing styles. Meanwhile, Shin is determined to show Mr. Sakamoto—who just so happens to be an opponent in this round—that he’s made progress!',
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
    105,
    'Sakamoto Days, Vol. 9: Hard Mode',
	'Yuto Suzuki',
	'Action, Comedy',
	'Sakamoto comes running to Shin’s aid and clashes violently with Shinaya, who’s being controlled by Gaku! Our heroes are striving to get information on X, who continues to operate in the shadows, but nothing has gone as planned during the JCC transfer test. How will it all end?!',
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
    105,
    'Sakamoto Days, Vol. 10: Reunion',
	'Yuto Suzuki',
	'Action, Comedy',
	'As Sakamoto and his friends hunt for the database at the JCC, Shin winds up in a serious duel with a teacher who might have information on what they want. Meanwhile, Sakamoto deals with Amane, a boy with a connection to X. Thanks to X’s schemes, the JCC faces an unprecedented crisis!',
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
    105,
    'Sakamoto Days, Vol. 11: One Blow',
	'Yuto Suzuki',
	'Action, Comedy',
	'When X’s forces attack the JCC, all hell breaks loose! While Satoda Sensei faces off with Kanaguri to protect the students, Sakamoto and Shin rush to secure Amane’s grandfather. But the whole situation gets even more hairy when Club Jam hypnotizes the entire school!',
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
    105,
    'Sakamoto Days, Vol. 12: Roll Film',
	'Yuto Suzuki',
	'Action, Comedy',
	'It’s an assassin showdown! Shishiba and Osaragi take on Yotsumura and his geisha on the streets of Kyoto. What happened between Shishiba and Yotsumura in the past to sour their mentor-disciple relationship? Meanwhile, chaos engulfs the JCC as the battle between Sakamoto and Kanaguri comes to a head!',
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
    105,
    'Sakamoto Days, Vol. 13: Reminiscence',
	'Yuto Suzuki',
	'Action, Comedy',
	'In order to avoid expulsion from the JCC, a young Sakamoto, Nagumo, and Akao are assigned a special mission—along with another outcast, Uzuki. The assassins close in on their target at a special department store for hit men, but unbeknownst to them, their actions there will alter the course of their futures forever…',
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
    105,
    'Sakamoto Days, Vol. 14: Bizarre Data',
	'Yuto Suzuki',
	'Action, Comedy',
	'A young Sakamoto and gang’s mission to assassinate Kindaka goes sideways, and they find themselves somehow working with their intended target to protect some VIPs from an assassination plot. They later learn that Kindaka is part of a special assassination group known as the Order! Can they survive the onslaught of hit men that lies in wait?!',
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
    105,
    'Sakamoto Days, Vol. 15: The Assassin Exhibit of the Century',
	'Yuto Suzuki',
	'Action, Comedy',
	'It’s the legendary fighter Hyo and sniper Heisuke versus the magnetic Kumanomi! Who will emerge victorious in the fierce battle between three assassins with different styles of killing? Meanwhile, at the abandoned warehouse where Slur is hiding out, Akao confronts the man who murdered her aunt!',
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
    105,
    'Sakamoto Days, Vol. 16: Encounter',
	'Yuto Suzuki',
	'Action, Comedy',
	'Sakamoto and friends are busy trying to get tickets to the Assassin Exhibition of the Century to stop Slur’s terrorist plot of assassinating the JAA’s chairman. To gain entry, Sakamoto puts his hopes in a black-market auction, but a ticket-buying battle breaks out with a mysterious person who’s trying to obstruct him!',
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
    105,
    'Sakamoto Days, Vol. 17: Entry',
	'Yuto Suzuki',
	'Action, Comedy',
	'Mafuyu tries to carry out his mission despite knowing that he is being used by X (slur). Shin desperately tries to convince him, but Daibutsu barges in!! Sakamoto and his friends run around in the exhibition hall, which has turned into a battlefield due to the next move of ORDER and X, who have begun to move...!?',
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
    106,
    'Jujutsu Kaisen, Vol. 1: Ryomen Sukuna',
	'Gege Akutami',
	'Adventure, Dark Fantasy, Supernatural',
	'Although Yuji Itadori looks like your average teenager, his immense physical strength is something to behold! Every sports club wants him to join, but Itadori would rather hang out with the school outcasts in the Occult Research Club. One day, the club manages to get their hands on a sealed cursed object. Little do they know the terror they’ll unleash when they break the seal...',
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
    106,
    'Jujutsu Kaisen, Vol. 2: Fearsome Womb',
	'Gege Akutami',
	'Adventure, Dark Fantasy, Supernatural',
	'When a cursed womb appears at a detention facility, Jujutsu High dispatches Itadori and the other first-years to handle the situation. However, the curse they encounter is far stronger than they ever expected! Itadori and friends now have two options: run and maybe live, or fight and die. While they are distracted, powerful curses with mysterious designs on Jujutsu High and Satoru Gojo are gathering...',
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
    106,
    'Jujutsu Kaisen, Vol. 3: Young Fish And Reverse Punishment',
	'Gege Akutami',
	'Adventure, Dark Fantasy, Supernatural',
	'Tensions are high as the Goodwill Event between the Tokyo and Kyoto campuses of Jujutsu High approaches. But before the competition can even begin, a couple of Kyoto students confront Fushiguro and Kugisaki. Meanwhile, Yuji’s training gets interrupted by a mysterious crime involving grotesque bodily alterations caused by a cursed spirit...',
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
    106,
    'Jujutsu Kaisen, Vol. 4: I''m Gonna Kill You!',
	'Gege Akutami',
	'Adventure, Dark Fantasy, Supernatural',
	'While investigating a strange set of mysterious deaths, Itadori meets Junpei, a troubled kid who is often bullied at school. However, Junpei is also befriended by the culprit behind the bloody incident—Mahito, a mischievous cursed spirit! Mahito sets in motion a devious plan involving Junpei, hoping to ensnare Itadori as well.',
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
    106,
    'Jujutsu Kaisen, Vol. 5: Kyoto Sister-School Goodwill Event',
	'Gege Akutami',
	'Adventure, Dark Fantasy, Supernatural',
	'Everyone’s surprised (and not necessarily in a good way) when they find out Itadori is still alive, but there’s no time for a heartwarming reunion when Jujutsu High is in the midst of an intense competition with their rivals from Kyoto! But good sportsmanship doesn’t seem to be in the cards once the authorities decide to eliminate the Sukuna threat once and for all...',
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
    106,
    'Jujutsu Kaisen, Vol. 6: Black Flash',
	'Gege Akutami',
	'Adventure, Dark Fantasy, Supernatural',
	'During the Goodwill Event, the Kyoto School''s authorities order their students to assassinate Itadori. However, Mahito and a horde of special grade curses and curse users complicate matters by attacking the students. The teachers move quickly to counterattack but find themselves cut off by a barrier. Can the students survive this demonic onslaught?!',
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
    106,
    'Jujutsu Kaisen, Vol. 7: The Origin Of Obedience',
	'Gege Akutami',
	'Adventure, Dark Fantasy, Supernatural',
	'Despite the injuries and losses they suffered in an attack on the Goodwill Event, the students of Jujutsu High have little time rest as people start dying under mysterious circumstances. Could these strange deaths have anything to do with Sukuna''s lost fingers?',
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
    106,
    'Jujutsu Kaisen, Vol. 8: Hidden Inventory',
	'Gege Akutami',
	'Adventure, Dark Fantasy, Supernatural',
	'Yuji Itadori and his classmates are fighting two of the three reincarnated Cursed Womb: Death Paintings brothers. Meanwhile, Megumi Fushiguro loses consciousness after finally defeating a special grade curse that possessed a Sukuna finger! Whoever wins the fight between Itadori and the brothers will be the one to secure the prized finger!',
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
    106,
    'Jujutsu Kaisen, Vol. 9: Premature Death',
	'Gege Akutami',
	'Adventure, Dark Fantasy, Supernatural',
	'Satoru Gojo and Suguru Geto have been assigned a mission to escort the Star Plasma Vessel to Master Tengen. When they’re ambushed by Toji Fushiguro, a mercenary known as the Sorcerer Killer, will Gojo and Geto survive? And will this be the turning point where Gojo becomes the world''s strongest exorcist while Geto embraces a life of ruin and rebellion?',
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
    106,
    'Jujutsu Kaisen, Vol. 10: Evening Festival',
	'Gege Akutami',
	'Adventure, Dark Fantasy, Supernatural',
	'In a world where cursed spirits feed on unsuspecting humans, fragments of the legendary and feared demon Ryomen Sukuna were lost and scattered about. Should any demon consume Sukuna’s body parts, the power they gain could destroy the world as we know it. Fortunately, there exists a mysterious school of jujutsu sorcerers who exist to protect the precarious existence of the living from the supernatural!',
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
    106,
    'Jujutsu Kaisen, Vol. 11: The Shibuya Incident--Gate Open--',
	'Gege Akutami',
	'Adventure, Dark Fantasy, Supernatural',
	'Despite the crowd of civilians and transfigured humans, Satoru Gojo is able to defeat the cursed spirits at Shibuya Station. But it’s a trap! The cursed spirits possess a special item that can even seal the all-powerful Gojo! Meanwhile, an unlikely ally suddenly contacts Yuji Itadori, who is on his way to the station!',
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
    106,
    'Jujutsu Kaisen, Vol. 12: The Shibuya Incident-Summon-',
	'Gege Akutami',
	'Adventure, Dark Fantasy, Supernatural',
	'In a world where cursed spirits feed on unsuspecting humans, fragments of the legendary and feared demon Ryomen Sukuna were lost and scattered about. Should any demon consume Sukuna’s body parts, the power they gain could destroy the world as we know it. Fortunately, there exists a mysterious school of jujutsu sorcerers who exist to protect the precarious existence of the living from the supernatural!',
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
    106,
    'Jujutsu Kaisen, Vol. 13: The Shibuya Train Incident--Thunderclap--',
	'Gege Akutami',
	'Adventure, Dark Fantasy, Supernatural',
	'Dagon has evolved into a terrifying curse, releasing a flood of endless cursed energy attacks at Nabito, Maki, and Nanami! At the same time, a group of curse users devoted to Geto attempt to summon the jujutsu world’s most terrifying threat.',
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
    106,
    'Jujutsu Kaisen, Vol. 14: The Shibuya Incident--Right And Wrong--',
	'Gege Akutami',
	'Adventure, Dark Fantasy, Supernatural',
	'In a world where cursed spirits feed on unsuspecting humans, fragments of the legendary and feared demon Ryomen Sukuna were lost and scattered about. Should any demon consume Sukuna’s body parts, the power they gain could destroy the world as we know it. Fortunately, there exists a mysterious school of jujutsu sorcerers who exist to protect the precarious existence of the living from the supernatural!',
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
    106,
    'Jujutsu Kaisen, Vol. 15: The Shibuya Incident--Transformation--',
	'Gege Akutami',
	'Adventure, Dark Fantasy, Supernatural',
	'Sukuna is on a murderous rampage. Meanwhile, invaluabe Jujutsu Sorcerers have been taken down, and even Kugisaki falls into Mahito’s trap! Feeling the burden of his sins, Itadori finds it hard to keep going, but he rushes off to help Kugisaki anyway. Can he reach her in time?!',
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
    106,
    'Jujutsu Kaisen, Vol. 16: The Shibuya Incident--Gate Closed--',
	'Gege Akutami',
	'Adventure, Dark Fantasy, Supernatural',
	'After he consumes Mahito’s soul, Geto reveals part of his nefarious plan to Itadori and the others. In that moment, Choso recognizes the evil sorcerer possessing Geto''s body and is filled with rage! Who is this evil sorcerer, and what relation do they have to Choso? Now that Gojo is imprisoned and the foundations of jujutsu society are crumbling, what will happen to the world as it devolves into destruction and chaos?!',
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
    106,
    'Jujutsu Kaisen, Vol. 17: Perfect Preparation',
	'Gege Akutami',
	'Adventure, Dark Fantasy, Supernatural',
	'Hunted down by Okkotsu and on the brink of death, Itadori recalls a troubling family scene from his past. But why is the former form of Noritoshi Kamo there? As the sorcerers begin to take action toward suppressing the lethal culling game, Maki pays the Zen’in clan a visit...',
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
    106,
    'Jujutsu Kaisen, Vol. 18: Fever',
	'Gege Akutami',
	'Adventure, Dark Fantasy, Supernatural',
	'In order to thwart the culling game, Itadori needs the help of Kinji Hakari, a third-year who is currently suspended from Jujutsu High, so he decides to participate in an underground fight club where Hakari works as a bookie. Meanwhile, Fushiguro infiltrates the fight club and heads for Hakari’s base of operations, but another Jujutsu High third-year is using their cursed technique to block his way!',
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
    106,
    'Jujutsu Kaisen, Vol. 19: Angry Man',
	'Gege Akutami',
	'Adventure, Dark Fantasy, Supernatural',
	'In order to add a rule that will serve as a loophole in the Culling Game, Itadori and Fushiguro set their sights on a player named Hiromi Higuruma, who has 100 points. But when they enter Tokyo Colony No. 1, the two get separated. They both find others willing to help them, however…',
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
    106,
    'Jujutsu Kaisen, Vol. 20: Sendai Colony--The Height Of The Feast--',
	'Gege Akutami',
	'Adventure, Dark Fantasy, Supernatural',
	'Fushiguro and Reggie have nearly crushed each other to death. Reggie makes a move to break the stalemate and bring their battle to its climax! Meanwhile, Okkotsu disrupts the four-way standoff between jujutsu fighters in the Sendai colony, leading to a fierce battle involving reincarnated sorcerers and a special grade cursed spirit!',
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
    106,
    'Jujutsu Kaisen, Vol. 21: Incredible Luck',
	'Gege Akutami',
	'Adventure, Dark Fantasy, Supernatural',
	'Hakari and Panda head for Tokyo No. 2 Colony in search of Kashimo. When they enter, they get separated, and Hakari faces Charles, a culling game player and wannabe manga creator! Meanwhile, Panda encounters Kashimo and finds himself overwhelmed by their difference in strength!',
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
    106,
    'Jujutsu Kaisen, Vol. 22: Rebirth',
	'Gege Akutami',
	'Adventure, Dark Fantasy, Supernatural',
	'A mysterious cursed spirit with a grudge against Maki flies into Sakurajima Colony. It evolves with incredible speed from cursed womb to adult form and threatens to overwhelm Maki and Noritoshi. Just then, two more combatants join the battle...',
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
    106,
    'Jujutsu Kaisen, Vol. 23: Stars and Oil',
	'Gege Akutami',
	'Adventure, Dark Fantasy, Supernatural',
	'Sukuna reveals that he is the Disgraced One whom the Angel wants to kill. While Itadori grapples with that realization, Kenjaku sets in motion plans involving various nations, throwing the culling game into further confusion! To make matters worse, Kenjaku then shows up at the Tombs of the Star Corridor where Master Tengen exists in seclusion!',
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
    106,
    'Jujutsu Kaisen, Vol. 24: Recurrence',
	'Gege Akutami',
	'Adventure, Dark Fantasy, Supernatural',
	'Military forces from foreign countries invade the culling game, seeking to harness the unlimited potential of cursed energy. However, the soldiers soon find themselves facing off against a horde of cursed spirits! While the merger with Tengen forges on, Fushiguro tries to help his sister leave the culling game and its endless cycle of killing…',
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
    106,
    'Jujutsu Kaisen, Vol. 25: Inhuman Makyo Shinjuku Showdown',
	'Gege Akutami',
	'Adventure, Dark Fantasy, Supernatural',
	'In order to assume complete control over Fushiguro’s body, Sukuna schemes to kill Tsumiki, whose flesh Yorozu has possessed. Meanwhile, Itadori and the others use the power of Kurusu and the Angel, who have barely escaped death, in an attempt to bring back Satoru Gojo! Sukuna is the strongest sorcerer in history, and Gojo is the strongest sorcerer of the present day... These two heavy hitters will finally clash!',
    NULL,
    '.jpg',
    NULL
);