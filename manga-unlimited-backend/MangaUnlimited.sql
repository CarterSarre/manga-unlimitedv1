USE MangaUnlimitedDB;

DROP TABLE IF EXISTS forum_comment;
DROP TABLE IF EXISTS forum_post;
DROP TABLE IF EXISTS volume_comments;
DROP TABLE IF EXISTS manga_comments;
DROP TABLE IF EXISTS user_ratings_volume;
DROP TABLE IF EXISTS user_ratings_manga;
DROP TABLE IF EXISTS volume_collection;
DROP TABLE IF EXISTS manga_collection;
DROP TABLE IF EXISTS users;
DROP TABLE IF EXISTS roles;
DROP TABLE IF EXISTS volume;
DROP TABLE IF EXISTS featured_manga;
DROP TABLE IF EXISTS manga;

CREATE TABLE manga (
    manga_id INT AUTO_INCREMENT PRIMARY KEY,
    title VARCHAR(255) NOT NULL,
    author VARCHAR(255) NOT NULL,
    genre VARCHAR(255) NOT NULL,
    synopsis TEXT,
    publish_Date DATE,
    cover_image VARCHAR(255) NOT NULL,
    rating DECIMAL(2, 1),
    INDEX (manga_id)
)AUTO_INCREMENT = 100;

CREATE TABLE featured_manga (
  id INT AUTO_INCREMENT PRIMARY KEY,
  manga_id INT NOT NULL,
  `order` INT NOT NULL,
  FOREIGN KEY (manga_id) REFERENCES manga(manga_id) ON DELETE CASCADE
);

CREATE TABLE volume (
    volume_id INT AUTO_INCREMENT PRIMARY KEY,
    manga_id INT,
    title VARCHAR(255) NOT NULL,
    author VARCHAR(255) NOT NULL,
    genre VARCHAR(255) NOT NULL,
    synopsis TEXT,
    publish_Date DATE,
    status VARCHAR(50) DEFAULT NULL,
    cover_image VARCHAR(255) NOT NULL,
    rating DECIMAL(2, 1),
    INDEX (volume_id),
    FOREIGN KEY (manga_id) REFERENCES manga(manga_id) ON DELETE SET NULL
)AUTO_INCREMENT = 100;

CREATE TABLE users (
    user_id INT AUTO_INCREMENT PRIMARY KEY,
    username VARCHAR(255) NOT NULL,
    email VARCHAR(255) NOT NULL,
    password VARCHAR(255) NOT NULL,
    isAdmin BOOLEAN DEFAULT FALSE,
    reset_password_token VARCHAR(255),
    reset_password_expires DATETIME,
    INDEX (user_id)
) AUTO_INCREMENT = 100;

CREATE TABLE manga_collection (
    user_id INT,
    manga_id INT,
    PRIMARY KEY (user_id, manga_id),
    FOREIGN KEY (user_id) REFERENCES users(user_id) ON DELETE CASCADE,
    FOREIGN KEY (manga_id) REFERENCES manga(manga_id) ON DELETE CASCADE
);

CREATE TABLE volume_collection (
    user_id INT,
    volume_id INT,
    manga_id INT,
    status ENUM('reading', 'read', 'plan to read') NOT NULL DEFAULT 'plan to read',
    PRIMARY KEY (user_id, volume_id),
    FOREIGN KEY (user_id) REFERENCES users(user_id) ON DELETE CASCADE,
    FOREIGN KEY (volume_id) REFERENCES volume(volume_id) ON DELETE CASCADE,
    FOREIGN KEY (manga_id) REFERENCES manga(manga_id) ON DELETE CASCADE
);

CREATE TABLE user_ratings_manga (
    rating_id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT,
    manga_id INT,
    rating DECIMAL(3, 1),
    UNIQUE (user_id, manga_id),
    FOREIGN KEY (user_id) REFERENCES users(user_id) ON DELETE CASCADE,
    FOREIGN KEY (manga_id) REFERENCES manga(manga_id) ON DELETE CASCADE
)AUTO_INCREMENT = 100;

CREATE TABLE user_ratings_volume (
    rating_id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT,
    volume_id INT,
    rating DECIMAL(2, 1),
    UNIQUE (user_id, volume_id),
    FOREIGN KEY (user_id) REFERENCES users(user_id) ON DELETE CASCADE,
    FOREIGN KEY (volume_id) REFERENCES volume(volume_id) ON DELETE CASCADE
)AUTO_INCREMENT = 100;

CREATE TABLE manga_comments (
    comment_id INT AUTO_INCREMENT PRIMARY KEY,
    manga_id INT,
    user_id INT,
    comment TEXT NOT NULL,
    date_posted TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (manga_id) REFERENCES manga(manga_id) ON DELETE CASCADE,
    FOREIGN KEY (user_id) REFERENCES users(user_id) ON DELETE CASCADE
)AUTO_INCREMENT = 100;

CREATE TABLE volume_comments (
    comment_id INT AUTO_INCREMENT PRIMARY KEY,
    volume_id INT,
    user_id INT,
    comment TEXT NOT NULL,
    date_posted TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (volume_id) REFERENCES volume(volume_id) ON DELETE CASCADE,
    FOREIGN KEY (user_id) REFERENCES users(user_id) ON DELETE CASCADE
)AUTO_INCREMENT = 100;

CREATE TABLE forum_post (
    post_id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT,
    title VARCHAR(50) NOT NULL,
    description TEXT NOT NULL,
    date_posted TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES users(user_id) ON DELETE CASCADE
)AUTO_INCREMENT = 100;

CREATE TABLE forum_comment (
    comment_id INT AUTO_INCREMENT PRIMARY KEY,
    post_id INT,
    user_id INT,
    comment VARCHAR(300) NOT NULL,
    date_posted TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (post_id) REFERENCES forum_post(post_id) ON DELETE CASCADE,
    FOREIGN KEY (user_id) REFERENCES users(user_id) ON DELETE CASCADE
)AUTO_INCREMENT = 100;

-- Drop Views
DROP VIEW IF EXISTS user_total_manga;
DROP VIEW IF EXISTS user_total_volumes;
DROP VIEW IF EXISTS user_top_genre;
DROP VIEW IF EXISTS user_top_author;
DROP VIEW IF EXISTS user_stats;

-- Create Views
CREATE VIEW user_total_manga AS
SELECT 
    u.user_id,
    u.username,
    COUNT(c.manga_id) AS total_manga_collected
FROM 
    users u
LEFT JOIN 
    manga_collection c ON u.user_id = c.user_id
GROUP BY 
    u.user_id, u.username;

CREATE VIEW user_total_volumes AS
SELECT 
    u.user_id,
    u.username,
    COUNT(v.volume_id) AS total_volumes_collected
FROM 
    users u
LEFT JOIN 
    volume_collection c ON u.user_id = c.user_id
LEFT JOIN 
    volume v ON c.volume_id = v.volume_id
GROUP BY 
    u.user_id, u.username;

CREATE VIEW user_top_genre AS
SELECT 
    u.user_id,
    u.username,
    g.genre,
    COUNT(g.genre) AS genre_count
FROM 
    users u
LEFT JOIN 
    manga_collection c ON u.user_id = c.user_id
LEFT JOIN 
    manga g ON c.manga_id = g.manga_id
GROUP BY 
    u.user_id, u.username, g.genre
HAVING 
    COUNT(g.genre) = (
        SELECT MAX(genre_count)
        FROM (
            SELECT 
                COUNT(g.genre) AS genre_count
            FROM 
                users u
            LEFT JOIN 
                manga_collection c ON u.user_id = c.user_id
            LEFT JOIN 
                manga g ON c.manga_id = g.manga_id
            GROUP BY 
                u.user_id, g.genre
        ) AS GenreCounts
    );

CREATE VIEW user_top_author AS
SELECT 
    u.user_id,
    u.username,
    a.author,
    COUNT(a.author) AS author_count
FROM 
    users u
LEFT JOIN 
    volume_collection c ON u.user_id = c.user_id
LEFT JOIN 
    volume a ON c.volume_id = a.volume_id
GROUP BY 
    u.user_id, u.username, a.author
HAVING 
    COUNT(a.author) = (
        SELECT MAX(author_count)
        FROM (
            SELECT 
                COUNT(a.author) AS author_count
            FROM 
                users u
            LEFT JOIN 
                volume_collection c ON u.user_id = c.user_id
            LEFT JOIN 
                volume a ON c.volume_id = a.volume_id
            GROUP BY 
                u.user_id, a.author
        ) AS AuthorCounts
    );

CREATE VIEW user_stats AS
SELECT 
    u.user_id,
    u.username,
    COALESCE(utmc.total_manga_collected, 0) AS total_manga_collected,
    COALESCE(utvc.total_volumes_collected, 0) AS total_volumes_collected,
    COALESCE(utg.genre, 'None') AS top_genre,
    COALESCE(uta.author, 'None') AS top_author
FROM 
    users u
LEFT JOIN 
    user_total_manga utmc ON u.user_id = utmc.user_id
LEFT JOIN 
    user_total_volumes utvc ON u.user_id = utvc.user_id
LEFT JOIN 
    user_top_genre utg ON u.user_id = utg.user_id
LEFT JOIN 
    user_top_author uta ON u.user_id = uta.user_id;

-- Create Triggers
DELIMITER //

CREATE TRIGGER update_manga_rating
AFTER INSERT ON user_ratings_manga
FOR EACH ROW
BEGIN
    UPDATE manga
    SET rating = (
        SELECT AVG(rating)
        FROM user_ratings_manga
        WHERE manga_id = NEW.manga_id
    )
    WHERE manga_id = NEW.manga_id;
END //

CREATE TRIGGER update_manga_rating_update
AFTER UPDATE ON user_ratings_manga
FOR EACH ROW
BEGIN
    UPDATE manga
    SET rating = (
        SELECT AVG(rating)
        FROM user_ratings_manga
        WHERE manga_id = NEW.manga_id
    )
    WHERE manga_id = NEW.manga_id;
END //

CREATE TRIGGER update_manga_rating_delete
AFTER DELETE ON user_ratings_manga
FOR EACH ROW
BEGIN
    UPDATE manga
    SET rating = (
        SELECT AVG(rating)
        FROM user_ratings_manga
        WHERE manga_id = OLD.manga_id
    )
    WHERE manga_id = OLD.manga_id;
END //

CREATE TRIGGER update_volume_rating
AFTER INSERT ON user_ratings_volume
FOR EACH ROW
BEGIN
    UPDATE volume
    SET rating = (
        SELECT AVG(rating)
        FROM user_ratings_volume
        WHERE volume_id = NEW.volume_id
    )
    WHERE volume_id = NEW.volume_id;
END //

CREATE TRIGGER update_volume_rating_update
AFTER UPDATE ON user_ratings_volume
FOR EACH ROW
BEGIN
    UPDATE volume
    SET rating = (
        SELECT AVG(rating)
        FROM user_ratings_volume
        WHERE volume_id = NEW.volume_id
    )
    WHERE volume_id = NEW.volume_id;
END //

CREATE TRIGGER update_volume_rating_delete
AFTER DELETE ON user_ratings_volume
FOR EACH ROW
BEGIN
    UPDATE volume
    SET rating = (
        SELECT AVG(rating)
        FROM user_ratings_volume
        WHERE volume_id = OLD.volume_id
    )
    WHERE volume_id = OLD.volume_id;
END //

DELIMITER ;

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
        'https://mangaunlimitedimages.blob.core.windows.net/manga-covers/one-piece-cover.jpg',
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
        'https://mangaunlimitedimages.blob.core.windows.net/manga-covers/berserk-cover.jpg',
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
        'https://mangaunlimitedimages.blob.core.windows.net/manga-covers/attack-on-titan-cover.jpg',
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
        'https://mangaunlimitedimages.blob.core.windows.net/manga-covers/one-punch-man-cover.jpg',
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
        'https://mangaunlimitedimages.blob.core.windows.net/manga-covers/chainsaw-man-cover.jpg',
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
        'https://mangaunlimitedimages.blob.core.windows.net/manga-covers/sakamoto-days-cover.jpg',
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
        'https://mangaunlimitedimages.blob.core.windows.net/manga-covers/jujutsu-kaisen-cover.jpg',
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
        'https://mangaunlimitedimages.blob.core.windows.net/manga-covers/my-hero-academia-cover.jpg',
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
        'https://mangaunlimitedimages.blob.core.windows.net/manga-covers/dragon-ball-cover.jpg',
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
        'https://mangaunlimitedimages.blob.core.windows.net/manga-covers/bleach-cover.jpg',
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
        'https://mangaunlimitedimages.blob.core.windows.net/manga-covers/death-note-cover.jpg',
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
	Kaneki survives the near-fatal attack and undergoes surgery but finds out that he has become a half-ghoul. As his hunger for human flesh escalates and he struggles to fulfill it by conventional means, he befriends some friendly ghouls who run a coffee shop and help him adjust to his new life. However, his newfound peace is short-lived as Kaneki gets caught in the middle of a war between his friends and the CCGs forces, whilst ghouls from all over Tokyo show interest in him.',
        '2011-09-08',
        'https://mangaunlimitedimages.blob.core.windows.net/manga-covers/tokyo-ghoul-cover.jpg',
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
When Naruto is subsequently appointed to Team 7, alongside new comrades Sasuke Uchiha and Sakura Haruno under the tutelage of veteran ninja Kakashi Hatake, he is forced to cooperate with others for the first time. Through rigorous training and taking on tough challenges, Naruto must grasp the value of teamwork and create his own path to be recognized as a full-fledged ninja by his village.',
        '1999-09-21',
        'https://mangaunlimitedimages.blob.core.windows.net/manga-covers/naruto-cover.jpg',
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
	Vagabond retells the story of Musashi Miyamoto, a renowned swordsman in Japan who aspires to be "Invincible Under the Heavens." He grows from a swordsman with a one-track mind to a warrior who realizes the significance of close friends, self-reflection, and life itself.',
        '1998-09-03',
        'https://mangaunlimitedimages.blob.core.windows.net/manga-covers/vagabond-cover.jpg',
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
        'https://mangaunlimitedimages.blob.core.windows.net/manga-covers/vinland-saga-cover.jpg',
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
        'https://mangaunlimitedimages.blob.core.windows.net/manga-covers/spy-x-family-cover.jpg',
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
        'https://mangaunlimitedimages.blob.core.windows.net/manga-covers/fullmetal-alchemist-cover.jpg',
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
        'https://mangaunlimitedimages.blob.core.windows.net/manga-covers/hunter-x-hunter-cover.jpg',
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
        '20th Century Boys',
        'Naoki Urasawa',
        'Mystery, Science Fiction, Thriller',
        'As the 20th century nears its end, a shared concern among people worldwide is that the world is evolving in an unfavorable way.
	Kenji Endo, a mild-mannered manager of a convenience store, faces financial difficulties while grappling with the sudden suicide of his old friend "Donkey" and the growing notoriety of a new cult led by a mysterious figure called "Friend." Kenji becomes increasingly uneasy until he discovers a few clues left behind by the deceased Donkey that reveal the cults true danger. Not only does the cult have a direct interest in Kenji and his childhood friends, but its ultimate goal threatens the entire world, and only Kenji and his friends can prevent it.
	As Kenji becomes involved in a perilous and intricate web of intrigue, he reunites with his childhood companions to uncover the truth connecting their past to the cults malevolent plan. Failure to succeed could bring devastating consequences, as the turn of the century approaches and the stakes are high - the end of the world.',
        '1999-09-27',
        'https://mangaunlimitedimages.blob.core.windows.net/manga-covers/20th-century-boys-cover.jpg',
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
        'https://mangaunlimitedimages.blob.core.windows.net/manga-covers/monster-cover.jpg',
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
        'https://mangaunlimitedimages.blob.core.windows.net/manga-covers/haikyu-cover.jpg',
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
        'https://mangaunlimitedimages.blob.core.windows.net/manga-covers/black-clover-cover.jpg',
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
        'Riichiro Inagaki',
        'Action, Comedy, Science Fiction',
        'An enigmatic beam of light left humanity paralyzed and turned them to stone, leaving the planet desolate for centuries. However, greenery now dominates the landscape with sprawling forests and cities. Taiju Ooki is reanimated from stasis and reunites with his friend Senkuu, who seeks to investigate the root cause of the anomaly and restore the planets former splendor. While Taiju wants to save his lover, Senkuu is focused on the bigger picture.
	They awaken Tsukasa Shishiou, a powerful figure, to help unravel the mysteries surrounding them. But they soon discover Tsukasa has his own motives. He sees the situation as a chance to rid the world of the chaos caused by modern technology and start anew. However, this clashes with Senkuus dedication to science, leading to an irreconcilable conflict between the two.',
        '2017-03-06',
        'https://mangaunlimitedimages.blob.core.windows.net/manga-covers/dr-stone-cover.jpg',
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
        'https://mangaunlimitedimages.blob.core.windows.net/manga-covers/blue-lock-cover.jpg',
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
        'https://mangaunlimitedimages.blob.core.windows.net/manga-covers/kagurabachi-cover.jpg',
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
        'https://mangaunlimitedimages.blob.core.windows.net/manga-covers/slam-dunk-cover.jpg',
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
        'https://mangaunlimitedimages.blob.core.windows.net/manga-covers/demon-slayer-cover.jpg',
        NULL
    );
    
INSERT INTO featured_manga (manga_id, `order`) VALUES (100, 1);
INSERT INTO featured_manga (manga_id, `order`) VALUES (101, 2);
INSERT INTO featured_manga (manga_id, `order`) VALUES (102, 3);
INSERT INTO featured_manga (manga_id, `order`) VALUES (103, 4);
INSERT INTO featured_manga (manga_id, `order`) VALUES (104, 5);
INSERT INTO featured_manga (manga_id, `order`) VALUES (105, 6);
INSERT INTO featured_manga (manga_id, `order`) VALUES (106, 7);
INSERT INTO featured_manga (manga_id, `order`) VALUES (107, 8);    

INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        100,
        'One Piece Vol. 1: Romance Dawn',
        'Eiichiro Oda',
        'Adventure, Fantasy, Action',
        'As a child, Monkey D. Luffy was inspired to become a pirate by listening to the tales of the buccaneer "Red-Haired" Shanks. But his life changed when Luffy accidentally ate the Gum-Gum Devil Fruit and gained the power to stretch like rubber...at the cost of never being able to swim again! Years later, still vowing to become the king of the pirates, Luffy sets out on his adventure...one guy alone in a rowboat, in search of the legendary "One Piece," said to be the greatest treasure in the world...',
        '2003-09-02',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/one-piece-vol-1.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        100,
        'One Piece Vol. 2: Buggy the Clown',
        'Eiichiro Oda',
        'Adventure, Fantasy, Action',
        'As a kid, Monkey D. Luffy vowed to become King of the Pirates and find the legendary treasure called the "One Piece." The enchanted Gum-Gum Fruit has given Luffy the power to stretch like rubber--and his new crewmate, the infamous pirate hunter Roronoa Zolo, strikes fear into the hearts of other buccaneers! But what chance does one rubber guy stand against Nami, a thief so tough she specializes in robbing pirates...or Captain Buggy, a fiendish pirate lord whose weird, clownish appearance conceals even weirder powers? It''s pirate vs. pirate in the second swashbuckling volume of One Piece!',
        '2003-12-16',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/one-piece-vol-2.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        100,
        'One Piece Vol. 3: Things That Can''t Be Faked',
        'Eiichiro Oda',
        'Adventure, Fantasy, Action',
        'Sure, lots of people say they want to be the King of the Pirates, but how many have the guts to do what it takes? When Monkey D. Luffy first set out to sea in a leaky rowboat, he had no idea what might lie over the horizon. Now he''s got a crew--sort of--in the form of swordsman Roronoa Zolo and treasure-hunting thief Nami. If he wants to prove himself on the high seas, Luffy will have to defeat the weird pirate lord Buggy the Clown. He''ll have to find a map to the Grand Line, the sea route where the toughest pirates sail. And he''ll have to face the Dread Captain Usopp, who claims to be a notorious pirate captain...but frankly, Usopp says a lot of things...',
        '2004-06-08',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/one-piece-vol-3.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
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
        '2004-08-17',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/one-piece-vol-4.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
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
        '2004-11-17',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/one-piece-vol-5.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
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
        '2005-03-01',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/one-piece-vol-6.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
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
        '2005-07-05',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/one-piece-vol-7.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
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
        '2005-10-10',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/one-piece-vol-8.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        100,
        'One Piece Vol. 9: Tears',
        'Eiichiro Oda',
        'Adventure, Fantasy, Action',
        'Luffy and crew must contend with "Saw-Tooth" Arlong and his nasty Fish-Man pirates, who specialize in using mafia tactics to squeeze the lifeblood from innocent villagers. Needless to say, it comes as a big surprise to everyone that pirate-hating Nami is actually a member of Arlong''s crew!',
        '2006-01-03',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/one-piece-vol-9.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        100,
        'One Piece Vol. 10: OK, Let''s Stand Up!',
        'Eiichiro Oda',
        'Adventure, Fantasy, Action',
        'Luffy''s navigator, Nami, has been working all along for "Saw-Tooth" Arlong to steal enough treasure to buy back her village. In return, the pirate has handed over her fortune to the Navy! Now Luffy and his crew prepare to risk their lives for Nami''s sake against their most ruthless opponent yet.',
        '2006-04-04',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/one-piece-vol-10.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        100,
        'One Piece Vol. 11: The Meanest Man in the East',
        'Eiichiro Oda',
        'Adventure, Fantasy, Action',
        'After almost drowning at the hands of "Saw-Tooth" Arlong, captain of the nasty Fish-Man pirates, Luffy bounces back with a few tricks up his sleeve. The fate of Coco Village, if not the rest of the East Blue, rests on the outcome of their final battle!',
        '2006-07-05',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/one-piece-vol-11.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        100,
        'One Piece Vol. 12: The Legend Begins',
        'Eiichiro Oda',
        'Adventure, Fantasy, Action',
        'Luffy narrowly escapes being executed by his old nemeses Lady Alvida and Buggy the Clown, but now he has the Navy hot on his trail. Leading the hunt is the relentless Captain Smoker, a man who has never let a pirate escape from his jurisdiction!',
        '3006-10-03',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/one-piece-vol-12.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        100,
        'One Piece Vol. 13: It''s All Right!',
        'Eiichiro Oda',
        'Adventure, Fantasy, Action',
        'No sooner have Luffy and crew escaped the bounty hunters of Whisky Peak than they become the target of a sinister criminal outfit known as Baroque Works. But the Straw Hat pirates have bigger worries, now that they''ve agreed to protect a very important person in return for untold riches.',
        '2007-01-02',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/one-piece-vol-13.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        100,
        'One Piece Vol. 14: Instinct',
        'Eiichiro Oda',
        'Adventure, Fantasy, Action',
        'Someone has given Dorry the Giant exploding ale and he''s not happy! Assuming it was Luffy and crew, he launches an all-out attack and is soundly defeated by the rubbery power of the Gum-Gum Rocket! But mystery is afoot--if Luffy didn''t slip the giant the exploding brew, just who did?',
        '2007-04-03',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/one-piece-vol-14.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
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
        '2007-08-07',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/one-piece-vol-15.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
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
        '2007-11-06',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/one-piece-vol-16.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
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
        '2008-03-04',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/one-piece-vol-17.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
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
        '2008-06-03',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/one-piece-vol-18.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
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
        '2008-10-07',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/one-piece-vol-19.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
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
        '2009-02-03',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/one-piece-vol-20.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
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
        '2009-06-02',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/one-piece-vol-21.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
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
        '2009-10-06',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/one-piece-vol-22.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        100,
        'One Piece Vol. 23: Vivi''s Adventure',
        'Eiichiro Oda',
        'Adventure, Fantasy, Action',
        'With all the Officer Agents defeated, only Crocodile and his final plan to destroy the palace stands in the way of peace. While Luffy battles it out with the evil Croc in the royal tombs, Vivi and the rest of the Straw Hats have to find the bomb before it blows up the capital--with everyone in it!',
        '2009-12-01',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/one-piece-vol-23.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        100,
        'One Piece Vol. 24: People''s Dreams',
        'Eiichiro Oda',
        'Adventure, Fantasy, Action',
        'As the Straw Hats leave Vivi and Alabasta behind, they discover a stowaway on board who wants to become a crew member! But can they trust this former Baroque Works agent?! Whether friend or foe, they''ll be needing all the help they can get when their Log Pose suddenly points to the sky!',
        '2010-01-05',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/one-piece-vol-24.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        100,
        'One Piece Vol. 25: The 100 Million Berry Man',
        'Eiichiro Oda',
        'Adventure, Fantasy, Action',
        'Talk about impossible! Luffy and the Straw Hats have to find a way to sail to an island in the sky, and the only one who can show them the way is known to be a greater liar than Usopp! It won''t be easy, but can they trust their lives to someone nobody believes in?!',
        '2010-01-05',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/one-piece-vol-25.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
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
        '2010-01-05',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/one-piece-vol-26.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        100,
        'One Piece Vol. 27: Overture',
        'Eiichiro Oda',
        'Adventure, Fantasy, Action',
        'The Straw Hats have been branded criminals for entering Skypiea without paying the toll! Their only chance for a way out is a series of challenges given to them by Kami''s vassals. Meanwhile, Nico Robin makes an important discovery about the island. Is there a city of gold hidden on Skypiea?',
        '2010-01-05',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/one-piece-vol-27.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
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
        '2010-01-05',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/one-piece-vol-28.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        100,
        'One Piece Vol. 29: Oratorio',
        'Eiichiro Oda',
        'Adventure, Fantasy, Action',
        'The Straw Hats have been stuck in a struggle for survival ever since Eneru made the ominous prediction that "in three hours, only five humans will be left standing on the island." Separated from each other, the crew eventually cross paths on the battlefield where the war for Skypiea is being waged!',
        '2010-02-02',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/one-piece-vol-29.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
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
        '2010-02-02',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/one-piece-vol-30.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        100,
        'One Piece Vol. 31: We''ll Be Here',
        'Eiichiro Oda',
        'Adventure, Fantasy, Action',
        'When Mont Blanc Noland reached the shores of ancient Jaya, his teachings of modern science only fueled the distrust the Shandians had toward outsiders. But if they follow his advice in order to save their dying tribe, they''ll have to sacrifice everything they hold sacred!',
        '2010-02-02',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/one-piece-vol-31.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        100,
        'One Piece Vol. 32: Love Song',
        'Eiichiro Oda',
        'Adventure, Fantasy, Action',
        'As the epic battle between the Straw Hats and almighty Eneru moves toward a dramatic finish, the crew must work together if they can ever hope to defeat this powerful enemy. Will they be able to ring the Golden Bell and save Skypiea? Or will this be a foe that even the Straw Hats cannot defeat?',
        '2010-02-02',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/one-piece-vol-32.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        100,
        'One Piece Vol. 33: Davy Back Fight!!',
        'Eiichiro Oda',
        'Adventure, Fantasy, Action',
        'After exploring the newest island, Long Ring Long Land, the Straw Hats meet the Foxy Pirates. Led by Foxy the Silver Fox, these new foes waste no time in challenging Luffy to a high stakes Davy Back Fight. Will Luffy accept the challenge of these dangerous new enemies?',
        '2010-02-02',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/one-piece-vol-33.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        100,
        'One Piece Vol. 34: The City of Water, Water Seven',
        'Eiichiro Oda',
        'Adventure, Fantasy, Action',
        'Before the Straw Hats can get the Merry Go fixed, they must face the Foxy Pirates in a game called a Davy Back Fight. Will the Straw Hats find a way to win the three challenges, or will they lose their crew? And what''s in store when Admiral Aokiji, who knows of Nico Robin''s mysterious past, finds them?',
        '2010-03-02',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/one-piece-vol-34.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        100,
        'One Piece Vol. 35: Captain',
        'Eiichiro Oda',
        'Adventure, Fantasy, Action',
        'Luffy and crewmate Usopp try hard to find a way to repair the Merry Go, but after Usopp is attacked and the money they had saved to repair the ship is stolen, Luffy must make the most difficult decision as a captain yet. What will become of their beloved ship? And where did Robin disappear to...?',
        '2010-03-02',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/one-piece-vol-35.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        100,
        'One Piece Vol. 36: The Ninth Justice',
        'Eiichiro Oda',
        'Adventure, Fantasy, Action',
        'Someone has tried to take the life of Iceberg, mayor of Water Seven, and he''s blaming Robin for the deed. But Robin has disappeared and left the Straw Hats under a cloud of suspicion! Now the crew members are on the run, looking for a way to clear their names. Could a mysterious group known as CP9 be to blame? Or is Robin really guilty?',
        '2010-03-02',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/one-piece-vol-36.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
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
        '2010-03-02',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/one-piece-vol-37.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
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
        '2010-03-02',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/one-piece-vol-38.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        100,
        'One Piece Vol. 39: Scramble',
        'Eiichiro Oda',
        'Adventure, Fantasy, Action',
        'Sanji, Usopp and Franky are on their own against the Navy as the rest of the Straw Hats hurry to catch up to the speeding Sea Train. But freeing Robin from the clutches of CP9 won''t be an easy task with a train full of enemies. And even if they do reach her, does she even want to be rescued?!',
        '2010-04-06',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/one-piece-vol-39.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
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
        '2010-04-06',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/one-piece-vol-40.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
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
        '2010-04-06',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/one-piece-vol-41.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        100,
        'One Piece Vol. 42: Pirates Vs. CP9',
        'Eiichiro Oda',
        'Adventure, Fantasy, Action',
        'The Straw Hats have infiltrated the Tower of Law to save Robin, but they still need a special key to release her. One of the CP9 assassins holds the right key, but Luffy and his crew may have to defeat them all. Can the Straw Hats thwart CP9 and rescue Robin?',
        '2010-04-06',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/one-piece-vol-42.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        100,
        'One Piece Vol. 43: Legend of a Hero',
        'Eiichiro Oda',
        'Adventure, Fantasy, Action',
        'Luffy has made it to the tower where Robin is being held captive, but in order to save her, he must first get past the deadly assassin Rob Lucci. The rest of the Straw Hats are busy fighting their own battles to find the key that will free Robin. Can the crew find the right key in time?!',
        '2010-04-06',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/one-piece-vol-43.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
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
        '2010-05-04',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/one-piece-vol-44.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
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
        '2010-05-04',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/one-piece-vol-45.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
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
        '2010-05-04',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/one-piece-vol-46.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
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
        '2010-05-04',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/one-piece-vol-47.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        100,
        'One Piece Vol. 48: Adventures of Oars',
        'Eiichiro Oda',
        'Adventure, Fantasy, Action',
        'The Straw Hats rush back into Thriller Bark in an all-out battle with Gecko Moria''s Zombie Generals. But Moria has a secret weapon: Oars, a massive zombie warrior who''s got all of Luffy''s fighting skills! Have the Straw Hats finally met an opponent too powerful to beat?',
        '2010-05-04',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/one-piece-vol-48.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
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
        '2010-06-01',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/one-piece-vol-49.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        100,
        'One Piece Vol. 50: Arriving Again',
        'Eiichiro Oda',
        'Adventure, Fantasy, Action',
        'The Straw Hats are in a desperate battle against time and Gecko Moria to get their shadows back before dawn. Gecko Moria unleashes his devastating power of a thousand shadows, but Luffy counters back with his "Gear" powers. To save his crew, will Luffy have to make the ultimate sacrifice?',
        '2010-06-01',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/one-piece-vol-50.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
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
        '2010-06-01',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/one-piece-vol-51.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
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
        '2010-06-01',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/one-piece-vol-52.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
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
        '2010-06-01',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/one-piece-vol-53.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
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
        '2010-07-06',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/one-piece-vol-54.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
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
        '2010-10-05',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/one-piece-vol-55.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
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
        '2011-02-01',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/one-piece-vol-56.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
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
        '2011-06-07',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/one-piece-vol-57.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        100,
        'One Piece Vol. 58: The Name of This Era Is "Whitebeard"',
        'Eiichiro Oda',
        'Adventure, Fantasy, Action',
        'With Whitebeard injured, the Navy launches a counterstrike to finish the pirate rebellion once and for all. And as the three Navy Admirals stand in his way, Luffy will need one last trick if he hopes to save his brother Ace from being executed.',
        '2011-09-13',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/one-piece-vol-58.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        100,
        'One Piece Vol. 59: Portgas D. Ace Dies',
        'Eiichiro Oda',
        'Adventure, Fantasy, Action',
        'As a child, Monkey D. Luffy dreamed of becoming King of the Pirates. But his life changed when he accidentally gained the power to stretch like rubber…at the cost of never being able to swim again! Years, later, Luffy sets off in search of the "One Piece," said to be the greatest treasure in the world...',
        '2011-12-06',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/one-piece-vol-59.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        100,
        'One Piece Vol. 60: My Little Brother',
        'Eiichiro Oda',
        'Adventure, Fantasy, Action',
        'With the epic Paramount War now over, the scene shifts back to when a young Luffy first met Ace. Luffy, Ace and their friend Sabo get into all types of trouble as they grow up in a tumultuous time. Then, back in the present, Luffy will need to find the strength to recover from the loss of his brother.',
        '2012-01-03',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/one-piece-vol-60.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        100,
        'One Piece Vol. 61: Romance Dawn for the New World',
        'Eiichiro Oda',
        'Adventure, Fantasy, Action',
        'Determined to become stronger and challenge the toughest seas in the world, Luffy and his crew decide to go into training. When they finally reunite years later, they will meet brand new enemies and adventures!',
        '2012-03-06',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/one-piece-vol-61.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        100,
        'One Piece Vol. 62: Adventure on Fish-Man Island',
        'Eiichiro Oda',
        'Adventure, Fantasy, Action',
        'Luffy and the Straw Hat crew board their trusted ship and head under the sea towards Fish-Man Island. However, getting in their way will be fierce pirates, underwater volcanoes, and a humongous sea creature!',
        '2012-05-01',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/one-piece-vol-62.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        100,
        'One Piece Vol. 63: Otohime and Tiger',
        'Eiichiro Oda',
        'Adventure, Fantasy, Action',
        'Luffy and the princess of Fish-Man Island escape the castle and head to the mysterious Forest of the Sea. Meanwhile, the kingdom is under attack by dark forces. What is the source of the hatred between humans and the merfolk?!',
        '2012-07-03',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/one-piece-vol-63.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        100,
        'One Piece Vol. 64: 100,000 Vs. 10',
        'Eiichiro Oda',
        'Adventure, Fantasy, Action',
        'With their queen dead, the people of Fish-Man Island carry on her will and hope to one day achieve her dream. But Hody Jones and the New Fish-Man pirates have other ideas, including ruling the kingdom themselves. The fate of Fish-Man Island will rest on Luffy’s shoulders, but will he destroy it instead?',
        '2012-09-04',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/one-piece-vol-64.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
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
        '2012-11-06',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/one-piece-vol-65.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        100,
        'One Piece Vol. 66: The Road Toward The Sun',
        'Eiichiro Oda',
        'Adventure, Fantasy, Action',
        'The battle for Fish-Man island continues as a giant ship threatens to collide with the island and destroy everything. Can the Straw Hat pirates defeat Hody Jones and create a new bond between humans and Fish-Men? And what strange new adventures await the crew and they finally step into the New World!',
        '2013-03-05',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/one-piece-vol-66.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        100,
        'One Piece Vol. 67: Cool Fight',
        'Eiichiro Oda',
        'Adventure, Fantasy, Action',
        'Now that they’ve reached the New World, the Straw Hat pirates are up against things they’ve never seen before! Dragons, centaurs and deadly samurai are just the tip of the iceberg compared to the true dangers of Punk Hazard! Can Luffy and his mates uncover the dark secrets of this mysterious island?!',
        '2013-06-04',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/one-piece-vol-67.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        100,
        'One Piece Vol. 68: Pirate Alliance',
        'Eiichiro Oda',
        'Adventure, Fantasy, Action',
        'As the adventures continue on Punk Hazard, Luffy decides to strike up an alliance with Trafalgar Law. But can he convince the rest of the Straw Hats to go along with it? And will this new team be formidable enough to take down Caesar Clown?',
        '2013-09-03',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/one-piece-vol-68.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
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
        '2013-12-03',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/one-piece-vol-69.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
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
        '2014-03-04',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/one-piece-vol-70.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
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
        '2014-06-03',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/one-piece-vol-71.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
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
        '2014-09-02',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/one-piece-vol-72.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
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
        '2015-01-06',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/one-piece-vol-73.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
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
        '2015-04-07',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/one-piece-vol-74.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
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
        '2015-08-04',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/one-piece-vol-75.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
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
        '2015-11-03',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/one-piece-vol-76.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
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
        '2016-02-02',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/one-piece-vol-77.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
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
        '2016-05-03',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/one-piece-vol-78.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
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
        '2016-08-02',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/one-piece-vol-79.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        100,
        'One Piece Vol. 80: Opening Speech',
        'Eiichiro Oda',
        'Adventure, Fantasy, Action',
        'The Straw Hats have successfully freed the people of Dressrosa from Doflamingo''s tyrranical grip, but can they make it off the island alive? With some of the Navy''s strongest officers on their tail, Luffy and his crew are going to need some new allies!',
        '2016-11-01',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/one-piece-vol-8.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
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
        '2017-02-07',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/one-piece-vol-81.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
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
        '2017-05-02',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/one-piece-vol-82.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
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
        '2017-08-01',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/one-piece-vol-83.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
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
        '2017-11-07',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/one-piece-vol-84.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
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
        '2018-02-06',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/one-piece-vol-85.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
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
        '2018-05-01',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/one-piece-vol-86.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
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
        '2018-08-07',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/one-piece-vol-87.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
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
        '2018-11-06',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/one-piece-vol-88.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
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
        '2019-02-05',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/one-piece-vol-89.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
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
        '2019-05-07',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/one-piece-vol-90.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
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
        '2019-08-06',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/one-piece-vol-91.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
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
        '2019-11-05',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/one-piece-vol-92.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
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
        '2020-04-07',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/one-piece-vol-93.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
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
        '2020-08-04',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/one-piece-vol-94.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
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
        '2020-12-01',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/one-piece-vol-95.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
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
        '2021-04-06',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/one-piece-vol-96.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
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
        '2021-08-24',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/one-piece-vol-97.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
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
        '2021-12-07',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/one-piece-vol-98.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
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
        '2022-05-03',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/one-piece-vol-99.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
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
        '2022-08-02',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/one-piece-vol-100.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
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
        '2022-12-06',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/one-piece-vol-101.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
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
        '2023-04-04',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/one-piece-vol-102.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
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
        '2023-07-04',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/one-piece-vol-103.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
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
        '2023-11-07',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/one-piece-vol-104.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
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
        '2024-03-12',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/one-piece-vol-105.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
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
        '2024-07-02',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/one-piece-vol-106.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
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
        '2003-10-22',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/berserk-vol-1.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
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
        '2004-01-14',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/berserk-vol-2.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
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
        '2004-04-14',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/berserk-vol-3.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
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
        '2004-07-14',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/berserk-vol-4.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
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
        '2004-10-13',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/berserk-vol-5.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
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
        '2005-01-19',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/berserk-vol-6.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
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
        '2005-05-11',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/berserk-vol-7.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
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
        '2005-07-13',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/berserk-vol-8.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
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
        '2005-10-12',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/berserk-vol-9.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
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
        '2006-01-26',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/berserk-vol-10.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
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
        '2006-04-12',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/berserk-vol-11.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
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
        '2006-07-12',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/berserk-vol-12.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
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
        '2006-09-27',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/berserk-vol-13.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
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
        '2006-12-06',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/berserk-vol-14.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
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
        '2007-01-31',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/berserk-vol-15.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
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
        '2007-03-28',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/berserk-vol-16.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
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
        '2007-05-30',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/berserk-vol-17.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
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
        '2007-07-25',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/berserk-vol-18.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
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
        '2007-09-26',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/berserk-vol-19.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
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
        '2007-11-28',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/berserk-vol-20.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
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
        '2008-01-23',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/berserk-vol-21.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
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
        '2008-03-26',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/berserk-vol-22.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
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
        '2008-05-28',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/berserk-vol-23.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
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
        '2008-07-23',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/berserk-vol-24.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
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
        '2008-09-24',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/berserk-vol-25.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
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
        '2008-11-26',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/berserk-vol-26.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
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
        '2009-01-28',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/berserk-vol-27.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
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
        '2009-03-25',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/berserk-vol-28.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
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
        '2009-05-27',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/berserk-vol-29.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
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
        '2009-07-22',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/berserk-vol-30.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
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
        '2009-09-30',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/berserk-vol-31.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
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
        '2009-11-25',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/berserk-vol-32.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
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
        '2010-01-27',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/berserk-vol-33.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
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
        '2010-09-15',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/berserk-vol-34.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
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
        '2011-09-21',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/berserk-vol-35.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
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
        '2012-09-19',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/berserk-vol-36.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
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
        '2013-11-20',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/berserk-vol-37.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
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
        '2017-07-05',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/berserk-vol-38.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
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
        '2018-07-11',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/berserk-vol-39.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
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
        '2019-09-25',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/berserk-vol-40.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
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
        '2022-11-15',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/berserk-vol-41.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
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
        '2012-06-19',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/attack-on-titan-vol-1.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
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
        '2012-09-11',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/attack-on-titan-vol-2.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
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
        '2012-12-04',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/attack-on-titan-vol-3.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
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
        '2013-03-26',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/attack-on-titan-vol-4.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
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
        '2013-06-04',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/attack-on-titan-vol-5.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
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
        '2013-08-27',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/attack-on-titan-vol-6.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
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
        '2013-09-24',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/attack-on-titan-vol-7.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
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
        '2013-10-29',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/attack-on-titan-vol-8.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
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
        '2013-11-26',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/attack-on-titan-vol-9.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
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
        '2013-12-31',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/attack-on-titan-vol-10.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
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
        '2014-01-28',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/attack-on-titan-vol-11.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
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
        '2014-04-29',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/attack-on-titan-vol-12.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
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
        '2014-08-26',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/attack-on-titan-vol-13.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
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
        '2014-11-04',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/attack-on-titan-vol-14.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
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
        '2015-03-17',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/attack-on-titan-vol-15.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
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
        '2015-08-25',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/attack-on-titan-vol-16.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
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
        '2015-12-15',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/attack-on-titan-vol-17.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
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
        '2016-04-05',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/attack-on-titan-vol-18.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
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
        '2016-08-02',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/attack-on-titan-vol-19.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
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
        '2016-12-27',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/attack-on-titan-vol-20.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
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
        '2017-04-25',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/attack-on-titan-vol-21.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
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
        '2017-08-01',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/attack-on-titan-vol-22.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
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
        '2017-12-19',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/attack-on-titan-vol-23.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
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
        '2018-04-10',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/attack-on-titan-vol-24.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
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
        '2018-07-03',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/attack-on-titan-vol-25.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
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
        '2018-12-04',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/attack-on-titan-vol-26.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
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
        '2019-04-09',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/attack-on-titan-vol-27.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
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
        '2019-08-13',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/attack-on-titan-vol-28.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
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
        '2019-12-03',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/attack-on-titan-vol-29.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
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
        '2020-04-14',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/attack-on-titan-vol-30.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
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
        '2020-08-25',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/attack-on-titan-vol-31.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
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
        '2020-12-22',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/attack-on-titan-vol-32.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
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
        '2021-05-04',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/attack-on-titan-vol-33.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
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
        '2021-10-19',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/attack-on-titan-vol-34.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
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
        '2015-09-01',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/one-punch-man-vol-1.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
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
        '2015-09-01',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/one-punch-man-vol-2.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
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
        '2015-11-03',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/one-punch-man-vol-3.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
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
        '2016-01-05',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/one-punch-man-vol-4.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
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
        '2016-03-01',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/one-punch-man-vol-5.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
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
        '2016-05-03',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/one-punch-man-vol-6.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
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
        '2016-07-05',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/one-punch-man-vol-7.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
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
        '2016-09-06',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/one-punch-man-vol-8.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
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
        '2016-11-01',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/one-punch-man-vol-9.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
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
        '2017-01-03',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/one-punch-man-vol-10.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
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
        '2017-03-07',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/one-punch-man-vol-11.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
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
        '2017-09-05',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/one-punch-man-vol-12.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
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
        '2018-03-06',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/one-punch-man-vol-13.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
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
        '2018-07-03',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/one-punch-man-vol-14.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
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
        '2019-01-01',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/one-punch-man-vol-15.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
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
        '2019-05-07',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/one-punch-man-vol-16.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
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
        '2019-08-06',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/one-punch-man-vol-17.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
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
        '2019-12-03',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/one-punch-man-vol-18.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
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
        '2020-03-03',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/one-punch-man-vol-19.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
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
        '2020-07-07',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/one-punch-man-vol-20.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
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
        '2020-10-06',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/one-punch-man-vol-21.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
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
        '2021-06-01',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/one-punch-man-vol-22.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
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
        '2021-10-05',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/one-punch-man-vol-23.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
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
        '2022-11-01',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/one-punch-man-vol-24.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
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
        '2022-05-02',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/one-punch-man-vol-25.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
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
        '2023-09-19',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/one-punch-man-vol-26.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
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
        '2024-01-16',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/one-punch-man-vol-27.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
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
        '2024-05-21',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/one-punch-man-vol-28.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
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
        '2024-11-05',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/one-punch-man-vol-29.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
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
        '2020-03-04',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/chainsaw-man-vol-1.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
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
        '2020-12-01',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/chainsaw-man-vol-2.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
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
        '2021-02-02',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/chainsaw-man-vol-3.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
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
        '2021-04-06',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/chainsaw-man-vol-4.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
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
        '2021-06-01',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/chainsaw-man-vol-5.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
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
        '2021-08-03',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/chainsaw-man-vol-6.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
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
        '2021-10-05',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/chainsaw-man-vol-7.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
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
        '2021-12-07',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/chainsaw-man-vol-8.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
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
        '2022-02-01',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/chainsaw-man-vol-9.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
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
        '2022-04-05',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/chainsaw-man-vol-10.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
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
        '2022-06-07',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/chainsaw-man-vol-11.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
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
        '2023-10-03',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/chainsaw-man-vol-12.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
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
        '2023-12-05',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/chainsaw-man-vol-13.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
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
        '2024-02-06',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/chainsaw-man-vol-14.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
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
        '2024-05-07',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/chainsaw-man-vol-15.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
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
        '2024-09-03',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/chainsaw-man-vol-16.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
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
        '2025-01-07',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/chainsaw-man-vol-17.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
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
        '2022-04-05',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/sakamoto-days-vol-1.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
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
        '2022-06-14',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/sakamoto-days-vol-2.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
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
        '2022-08-09',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/sakamoto-days-vol-3.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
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
        '2022-10-11',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/sakamoto-days-vol-4.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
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
        '2022-12-13',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/sakamoto-days-vol-5.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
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
        '2023-02-14',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/sakamoto-days-vol-6.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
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
        '2023-04-11',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/sakamoto-days-vol-7.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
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
        '2023-06-06',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/sakamoto-days-vol-8.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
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
        '2023-08-01',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/sakamoto-days-vol-9.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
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
        '2023-12-05',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/sakamoto-days-vol-10.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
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
        '2024-04-02',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/sakamoto-days-vol-11.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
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
        '2024-06-04',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/sakamoto-days-vol-12.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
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
        '2024-09-03',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/sakamoto-days-vol-13.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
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
        '2024-11-05',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/sakamoto-days-vol-14.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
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
        '2019-12-03',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/jujutsu-kaisen-vol-1.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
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
        '2020-02-04',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/jujutsu-kaisen-vol-2.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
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
        '2020-04-07',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/jujutsu-kaisen-vol-3.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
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
        '2020-06-02',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/jujutsu-kaisen-vol-4.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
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
        '2020-08-04',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/jujutsu-kaisen-vol-5.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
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
        '2020-10-06',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/jujutsu-kaisen-vol-6.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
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
        '2020-12-01',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/jujutsu-kaisen-vol-7.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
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
        '2021-02-02',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/jujutsu-kaisen-vol-8.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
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
        '2021-04-06',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/jujutsu-kaisen-vol-9.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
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
        '2021-06-01',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/jujutsu-kaisen-vol-10.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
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
        '2021-08-03',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/jujutsu-kaisen-vol-11.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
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
        '2021-10-05',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/jujutsu-kaisen-vol-12.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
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
        '2021-12-07',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/jujutsu-kaisen-vol-13.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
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
        '2022-02-01',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/jujutsu-kaisen-vol-14.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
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
        '2022-04-05',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/jujutsu-kaisen-vol-15.jpg',
		NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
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
        '2022-06-21',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/jujutsu-kaisen-vol-16.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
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
        '2022-08-16',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/jujutsu-kaisen-vol-17.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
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
        '2022-12-20',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/jujutsu-kaisen-vol-18.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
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
        '2023-03-21',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/jujutsu-kaisen-vol-19.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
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
        '2023-08-15',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/jujutsu-kaisen-vol-20.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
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
        '2023-11-21',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/jujutsu-kaisen-vol-21.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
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
        '2024-04-16',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/jujutsu-kaisen-vol-22.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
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
        '2024-08-20',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/jujutsu-kaisen-vol-23.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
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
        '2024-12-10',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/jujutsu-kaisen-vol-24.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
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
        '2025-03-11',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/jujutsu-kaisen-vol-25.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        107,
        'My Hero Academia, Vol. 1: Izuku Midoriya: Origin',
        'Kohei Horikoshi',
        'Adventure, Science Fantasy, Superhero',
        'Middle school student Izuku Midoriya wants to be a hero more than anything, but he hasn’t got an ounce of power in him. With no chance of ever getting into the prestigious U.A. High School for budding heroes, his life is looking more and more like a dead end. Then an encounter with All Might, the greatest hero of them all, gives him a chance to change his destiny...',
        '2015-08-04',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/my-hero-academia-vol-1.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        107,
        'My Hero Academia, Vol. 2: Rage, You Damned Nerd',
        'Kohei Horikoshi',
        'Adventure, Science Fantasy, Superhero',
        'Getting into U.A. High School was difficult enough, but it was only the beginning of Midoriya’s long road toward becoming a superhero. The new students all have amazing powers, and although Midoriya has inherited All Might’s abilities, he can barely control them. What’s more, the first-year students are told they will have to compete just to avoid being expelled!',
        '2015-11-03',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/my-hero-academia-vol-2.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        107,
        'My Hero Academia, Vol. 3: All Might',
        'Kohei Horikoshi',
        'Adventure, Science Fantasy, Superhero',
        'A sinister group of villains has attacked the first-year U.A. students, but their real target is All Might. It’s all that Midoriya and his classmates can do to hold them off until reinforcements arrive. All Might joins the battle to protect the kids, but as his power runs out, he may be forced into an extremely dangerous bluff!',
        '2016-02-02',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/my-hero-academia-vol-3.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        107,
        'My Hero Academia, Vol. 4: The Boy Born With Everything',
        'Kohei Horikoshi',
        'Adventure, Science Fantasy, Superhero',
        'The U.A. High sports festival is a chance for the budding heroes to show their stuff and find a superhero mentor. The students have already struggled through a grueling preliminary round, but now they have to team up to prove they’re capable of moving on to the next stage. The whole country is watching, and so are the shadowy forces that attacked the academy...',
        '2016-05-03',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/my-hero-academia-vol-4.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        107,
        'My Hero Academia, Vol. 5: Shoto Todoroki: Origin',
        'Kohei Horikoshi',
        'Adventure, Science Fantasy, Superhero',
        'The final stages of the U.A. High sports festival promise to be explosive, as Uraraka takes on Bakugo in a head-to-head match! Bakugo never gives anyone a break, and the crowd holds its breath as the battle begins. The finals will push the students of Class 1-A to their limits and beyond!',
        '2016-08-02',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/my-hero-academia-vol-5.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        107,
        'My Hero Academia, Vol. 6: Struggling',
        'Kohei Horikoshi',
        'Adventure, Science Fantasy, Superhero',
        'In the aftermath of the sports festival, the Class 1-A students begin their internships. Midoriya goes to study under Gran Torino, who was once All Might’s mentor. Gran Torino appears to be a washed-up nutjob, but the old hero still has more moves than a football team, and Midoriya has a lot to learn! Elsewhere, the League of Villains enacts another sinister plot and unleashes a terrifying new enemy!',
        '2016-11-01',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/my-hero-academia-vol-6.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        107,
        'My Hero Academia, Vol. 7: Katsuki Bakugo: Origin',
        'Kohei Horikoshi',
        'Adventure, Science Fantasy, Superhero',
        'Midoriya has learned a few tricks from Gran Torino, but some things just have to be experienced to be understood. Even though he’s not ready, when the League of Villains attacks in the town of Hosu, Midoriya rushes to help Ida, who is engaged in a life-and-death struggle with Hero Killer Stain. Stain has some very particular ideas about heroes and their place in society—and he means to purge the world of every hero he can find!',
        '2017-02-07',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/my-hero-academia-vol-7.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        107,
        'My Hero Academia, Vol. 8: Yaoyorozu Rising',
        'Kohei Horikoshi',
        'Adventure, Science Fantasy, Superhero',
        'The U.A. students have reached the practical portion of their final exam, but they didn’t expect to have to beat their own teachers in order to pass! Paired with his archrival Bakugo, Midoriya has to try to take on none other than All Might himself. Working with Bakugo is one thing, but is giving everything he’s got to beat All Might more than Midoriya can handle? And in a nearby arena, Yaoyorozu and Todoroki endure a similar struggle. Meanwhile, a sinister new adversary prepares to make a move...',
        '2017-05-02',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/my-hero-academia-vol-8.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        107,
        'My Hero Academia, Vol. 9: My Hero',
        'Kohei Horikoshi',
        'Adventure, Science Fantasy, Superhero',
        'It’s off to summer camp for Midoriya and the U.A. students! But this is no ordinary vacation—it’s high-impact training where the students are expected to develop their Quirks even further! The teachers have set up some tough challenges, but none will be as difficult and as life changing as the threat a new group of enemies poses. What’s even worse is who the villains’ target is and why...',
        '2017-08-01',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/my-hero-academia-vol-9.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        107,
        'My Hero Academia, Vol. 10: All for One',
        'Kohei Horikoshi',
        'Adventure, Science Fantasy, Superhero',
        'The League of Villains has kidnapped Bakugo, and the resulting negative publicity has thrown U.A. into a huge uproar. With the public’s trust in heroes threatened, the faculty convenes to figure out what to do. But Midoriya and the students of Class 1-A have plans of their own—an operation to rescue Bakugo that could get them thrown out of school!',
        '2017-11-07',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/my-hero-academia-vol-10.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        107,
        'My Hero Academia, Vol. 11: End of the Beginning, Beginning of the End',
        'Kohei Horikoshi',
        'Adventure, Science Fantasy, Superhero',
        'Bakugo’s abduction by the League of Villains was a carefully calculated move designed to draw out the heroes—All Might in particular—and destroy them. Midoriya and his friends set out on a rescue mission that eventually pulls in not only All Might but also several other heroes! The casualties mount, until at last the mastermind of the plot appears—All for One, the only villain powerful enough to take on All Might head-to-head and possibly win!',
        '2018-02-06',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/my-hero-academia-vol-11.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        107,
        'My Hero Academia, Vol. 12: The Test',
        'Kohei Horikoshi',
        'Adventure, Science Fantasy, Superhero',
        'Class 1-A is working on developing their ultimate moves—a process that will test their strength and creativity in all-new ways! To help them out, Mei Hatsume, a student from the Support Course, is brought in to develop improvements to their costumes. The attention from Mei might be more than Midoriya can handle, but he’ll need every edge he can get to pass the next hurdle for the students of U.A.—the Provisional Licensing Exam!',
        '2018-04-03',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/my-hero-academia-vol-12.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        107,
        'My Hero Academia, Vol. 13: A Talk About Your Quirk',
        'Kohei Horikoshi',
        'Adventure, Science Fantasy, Superhero',
        'The students of Class 1-A have reached another milestone—the Provisional Licensing Exam. After making it through the first part of the test, they ready themselves for the next phase, which takes place in a simulated disaster area. Midoriya and his friends have to rescue as many victims as they can, and although the students of rival Shiketsu High are technically supposed to be helping, competition between them is fierce and even dangerous! As the scenario unfolds and villains arrive to shake things up, the U.A. students will have to find new ways to work with each other and make use of their Quirks.',
        '2018-06-05',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/my-hero-academia-vol-13.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        107,
        'My Hero Academia, Vol. 14: Overhaul',
        'Kohei Horikoshi',
        'Adventure, Science Fantasy, Superhero',
        'Summer vacation is over, and it’s back to school for the students of U.A. High! But before classes can get started, Midoriya and Bakugo need to settle a beef between them that’s been a long time coming. Even if they can get past this bump in the road on the way to becoming superheroes, the hurdles will just keep getting higher and higher—the hero work studies in the upcoming year will bring them even closer to their goal...or their destruction!',
        '2018-08-07',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/my-hero-academia-vol-14.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        107,
        'My Hero Academia, Vol. 15: Fighting Fate',
        'Kohei Horikoshi',
        'Adventure, Science Fantasy, Superhero',
        'A new and sinister enemy appears in the form of Chisaki Kai, the young leader of the Hassaikai yakuza gang. Looking to fill the power vacuum left by All For One, Chisaki makes contact with the League of Villains to gain possible support. When a chance run-in with a scared little girl brings Midoriya and his mentor Mirio face-to-face with Chisaki, none of them have any idea how much their lives are about to change...',
        '2018-10-02',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/my-hero-academia-vol-15.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        107,
        'My Hero Academia, Vol. 16: Red Riot',
        'Kohei Horikoshi',
        'Adventure, Science Fantasy, Superhero',
        'The Hassaikai crime gang, led by the young boss Chisaki, has been working on a plan to distribute a Quirk-destroying drug. The key to this evil scheme is the young girl Eri, held prisoner in Chisaki’s hideout. Nighteye asks other heroes to form a team to launch a rescue attempt—and the students of Class 1-A are going into the lion’s den with them! But Nighteye, who can see the future, refuses to look at the fates of anyone on the mission...',
        '2018-12-04',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/my-hero-academia-vol-16.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        107,
        'My Hero Academia, Vol. 17: Lemillion',
        'Kohei Horikoshi',
        'Adventure, Science Fantasy, Superhero',
        'The raid on the Hassaikai gang is in full swing, and the heroes plunge into the darkness toward their ultimate confrontation. Lemillion engages Overhaul in an attempt to rescue Eri, and the battle reaches a new level of intensity. Midoriya is desperate to help his mentor, but what fate has Nighteye foreseen for them all in this clash? And does the key to Midoriya’s survival lie in Eri herself?',
        '2019-02-05',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/my-hero-academia-vol-17.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        107,
        'My Hero Academia, Vol. 18: Bright Future',
        'Kohei Horikoshi',
        'Adventure, Science Fantasy, Superhero',
        'Midoriya is in the fight of his life—an all-out battle with Overhaul, who has unleashed his terrifying power. Midoriya is matching it with his own power, pushing One For All to 100 percent. Only by relying on Eri’s restoration Quirk can he hope to take down Overhaul. If Midoriya manages to walk away from this fight, his life will never be the same again...',
        '2019-04-02',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/my-hero-academia-vol-18.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        107,
        'My Hero Academia, Vol. 19: School Festival',
        'Kohei Horikoshi',
        'Adventure, Science Fantasy, Superhero',
        'In the wake of tragedy, Class 1-A prepares for the upcoming culture festival. While the students are busy planning for success, other forces are at work with their own agendas, and Midoriya, amid the preparations, continues to train with All Might. But when he runs into the failed hero Gentle Criminal, what lesson will he learn?',
        '2019-06-04',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/my-hero-academia-vol-19.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        107,
        'My Hero Academia, Vol. 20: School Festival Start!!',
        'Kohei Horikoshi',
        'Adventure, Science Fantasy, Superhero',
        'With All Might in retirement, Endeavor takes up the mantle of the number one hero, a position he’s coveted for years. But now that he has it, he’s not entirely comfortable with the responsibilities and risks that come with it—both heroes and villains are always gunning for number one. What does the future hold for Midoriya, and what do his dreams about One For All mean?',
        '2019-08-06',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/my-hero-academia-vol-20.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        107,
        'My Hero Academia, Vol. 21: Why He Gets Back Up',
        'Kohei Horikoshi',
        'Adventure, Science Fantasy, Superhero',
        'Endeavor and Dabi’s battle rages across the city as Endeavor fights to solidify his new position as the number one hero. Hawks provides support, but where do his loyalties really lie? Midoriya experiences a cryptic dream about the past—what secrets do the previous wielders of One For All have to show him? Then Class 1-A’s joint battle training with Class B begins.',
        '2019-10-01',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/my-hero-academia-vol-21.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        107,
        'My Hero Academia, Vol. 22: That Which Is Inherited',
        'Kohei Horikoshi',
        'Adventure, Science Fantasy, Superhero',
        'In the third match of the joint battle training, the students of Class 1-A have their hands full dealing with the unexpected creativity of Class B’s Quirk use. These matches give everyone a chance to reflect on exactly where they all stand in relation to each other, and on the events in their lives that have brought them to this point. Then it’s time for Bakugo to show what he’s learned...',
        '2019-12-03',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/my-hero-academia-vol-22.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        107,
        'My Hero Academia, Vol. 23: Our Brawl',
        'Kohei Horikoshi',
        'Adventure, Science Fantasy, Superhero',
        'The final match of the battle training between Class A and Class B continues. Zapped by Shinso’s mind control, Midoriya enters a fugue state where he meets one of the former users of One For All. What powerful Quirks have yet to be unlocked? Midoriya will surely need the full potential of One For All someday, but in the meantime, a new enemy—the Meta Liberation Army—begins to make its moves.',
        '2020-02-04',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/my-hero-academia-vol-23.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        107,
        'My Hero Academia, Vol. 24: All It Takes Is One Bad Day',
        'Kohei Horikoshi',
        'Adventure, Science Fantasy, Superhero',
        'A new player emerges in the underground world of villains in the form of the Meta Liberation Army. Led by the CEO of the Detnerat Corporation, the MLA is preparing for a new metahuman revolution. In their eyes, the League of Villains is an obstacle to be removed, but Tomura and his band of miscreants aren’t about to go down quietly. It’s army versus league in all-out war, and dominance must be established.',
        '2020-06-02',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/my-hero-academia-vol-24.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        107,
        'My Hero Academia, Vol. 25: Tomura Shigaraki: Origin',
        'Kohei Horikoshi',
        'Adventure, Science Fantasy, Superhero',
        'Since the terrifying incident when Tomura’s Quirk manifested, only the greatest villain of them all, All For One, has been able to speak to the broken young boy’s heart. The consequences of that fateful meeting play out in the present as Tomura and Re-Destro, the leader of the Meta Liberation Army, battle for supremacy—and if it takes leveling a whole city to sort out who’s on top, so be it!',
        '2020-10-06',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/my-hero-academia-vol-25.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        107,
        'My Hero Academia, Vol. 26: The High Deep Blue Sky',
        'Kohei Horikoshi',
        'Adventure, Science Fantasy, Superhero',
        'What would the world be like if 80 percent of the population manifested superpowers called ''Quirks''? Heroes and villains would be battling it out everywhere! Being a hero would mean learning to use your power, but where would you go to study? The Hero Academy of course! But what would you do if you were one of the 20 percent who were born Quirkless? Middle school student Izuku Midoriya wants to be a hero more than anything, but he hasn''t got an ounce of power in him. With no chance of ever getting into the prestigious U.A. High School for budding heroes, his life is looking more and more like a dead end. Then an encounter with All Might, the greatest hero of them all, gives him a chance to change his destiny ... While preparing for a big villian attack, Eraser Head and Present Mic pay a visit to Tartarus prison, while Midoriya, Bakugo, and Todoroki begin training under Endeavor in order to become fighters who can stand on their own.',
        '2021-01-05',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/my-hero-academia-vol-26.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        107,
        'My Hero Academia, Vol. 27: One''s Justice',
        'Kohei Horikoshi',
        'Adventure, Science Fantasy, Superhero',
        'The confrontation between the heroes and the villains of the Paranormal Liberation Front is about to kick off! With so much at stake, even the students of U.A. have joined the heroes to help in the coming battles. Within the PLF, Hawks continues to play a dangerous game as a double agent, but the villains have fearsome resources of their own, including whatever lurks in the doctor’s lab. Plus, with every moment that passes, Tomura Shigaraki comes closer to his ultimate form... When it all gets started, there won’t be any going back!',
        '2021-04-06',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/my-hero-academia-vol-27.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        107,
        'My Hero Academia, Vol. 28: The Thrill of Destruction',
        'Kohei Horikoshi',
        'Adventure, Science Fantasy, Superhero',
        'The all-out war against the Paranormal Liberation Front continues at the hospital and the mountain villa! Mirko desperately battles High-Ends in order to reach Tomura’s stasis tank, knowing exactly how much is at stake if she fails. At the PLF hideout, Dabi is determined to roast Hawks, but Tokoyami isn’t about to let his mentor fall. Meanwhile, while helping to evacuate the city, Midoriya senses an ominous presence in the hospital... With things going from bad to worse, and the heroes’ forces battered and stretched thin, Midoriya realizes the time has come for him to join the fight, even if it may be his last.',
        '2021-06-01',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/my-hero-academia-vol-28.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        107,
        'My Hero Academia, Vol. 29: Katsuki Bakugo Rising',
        'Kohei Horikoshi',
        'Adventure, Science Fantasy, Superhero',
        'Tomura Shigaraki has finally awakened, and as he begins to unleash his savage powers, the heroes realize it’s going to take everyone and everything they have to stop him. Several heroes have been lost already, and even as the number one hero, Endeavor, takes on Tomura, Midoriya and Bakugo must put themselves on the line. Meanwhile, the massive villain Gigantomachia rampages toward Jaku City, and it seems nothing can stop him—but the students of U.A. are determined to succeed or die trying...',
        '2021-09-07',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/my-hero-academia-vol-29.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        107,
        'My Hero Academia, Vol. 30: Dabi''s Dance',
        'Kohei Horikoshi',
        'Adventure, Science Fantasy, Superhero',
        'Midoriya and Tomura have finally come to blows and the battle intensifies as Tomura tries to steal One For All. The clash extends into the One For All spirit realm, where the previous users and even All For One join the struggle. While the battle for the ultimate Quirk rages, the other heroes and villains duke it out. Ochaco finds herself taking on Toga, who doesn’t want a fight so much as a heart-to-heart? Then, Dabi finally arrives in Jaku City with a shocking revelation...',
        '2022-03-01',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/my-hero-academia-vol-30.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        107,
        'My Hero Academia, Vol. 31: Izuku Midoriya and Toshinori Yagi',
        'Kohei Horikoshi',
        'Adventure, Science Fantasy, Superhero',
        'In the aftermath of the battle in Jaku City, the forces of good are reeling. With so many heroes dead, it seems like society itself is on the verge of collapse. Although Midoriya and the others have managed to drive off Tomura, All For One is only just getting started. As the dust settles, the Todoroki family must finally face their troubled past, and Midoriya begins to understand what One For All really is and that reaching his full potential might test his convictions...',
        '2022-07-05',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/my-hero-academia-vol-31.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        107,
        'My Hero Academia, Vol. 32: Your Turn',
        'Kohei Horikoshi',
        'Adventure, Science Fantasy, Superhero',
        'With society wavering on the verge of collapse in the wake of the recent chaos, Midoriya has left his school and friends behind in order to save whatever lives he can out on the streets and lure All For One into the open. But the mastermind villain has his own plans and sends villains for hire after Midoriya, including one familiar face. Chief among these hired guns is Lady Nagant—a fallen former hero who delivers plenty of bang for her buck.',
        '2022-10-04',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/my-hero-academia-vol-32.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        107,
        'My Hero Academia, Vol. 33: From Class A to One For All',
        'Kohei Horikoshi',
        'Adventure, Science Fantasy, Superhero',
        'Knowing that All For One has put a target on his back, Midoriya has left U.A., hoping to draw the villains away from everyone he cares about. But his friends know the newest bearer of One For All shouldn’t handle this burden alone, so they set out to bring him back. The forces of good need every hero they can find as the unfolding crisis in Japan now has global ramifications, with even foreign heroes itching to join the fight...',
        '2023-02-07',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/my-hero-academia-vol-33.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        107,
        'My Hero Academia, Vol. 34: United States of America',
        'Kohei Horikoshi',
        'Adventure, Science Fantasy, Superhero',
        'All For One’s will has taken root in Tomura’s mind, and this new entity is now a global threat. Even so, the United Nations is hesitant to dispatch heroes to Japan, but Star and Stripe—the U.S.A.’s number one hero—arrives to tackle this menace head-on. In the skies over the Pacific, the combatants size each other up, trying to gain an advantage, but there’s no telling who’ll be left standing after the dust settles on this epic duel...',
        '2023-05-02',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/my-hero-academia-vol-34.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        107,
        'My Hero Academia, Vol. 35: Battle Flame',
        'Kohei Horikoshi',
        'Adventure, Science Fantasy, Superhero',
        'The ultimate war between heroes and villains looms in the near future as both sides regroup. Japan’s heroes weave their plans in the lead-up, but will spies within U.A. give it all away? The Hero Course students will have their parts to play as well, and Midoriya himself will have a major role. If things work out, the heroes hope to divide and conquer, but even the best-laid plans rarely survive contact with the enemy...',
        '2023-09-05',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/my-hero-academia-vol-35.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        107,
        'My Hero Academia, Vol. 36: Two Flashfires',
        'Kohei Horikoshi',
        'Adventure, Science Fantasy, Superhero',
        'The plan to engage the villains on the heroes’ terms has mostly succeeded. Now in different locations around Japan, the heroes and U.A. students take on the villains in all-out battles! First, Todoroki squares off against Dabi with terrifying intensity. Elsewhere, Endeavor and Hawks hope to turn the tables on All For One, but the villain mastermind has one last trick up his sleeve. Finally, it’s Tomura’s new and improved body versus the crew at the airborne U.A., where the youngest heroes have critical roles to play!',
        '2023-12-05',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/my-hero-academia-vol-36.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        107,
        'My Hero Academia, Vol. 37: Those Who Defend, Those Who Violate',
        'Kohei Horikoshi',
        'Adventure, Science Fantasy, Superhero',
        'The terrifying fusion of Tomura and All For One now seems unstoppable. Since the villains have the upper hand, even the president of the United States is considering the unthinkable—capitulating to Tomura. But Mirko, Edgeshot, and Jeanist are still on the scene, holding on for dear life. The heroes’ big plan was always to pit Midoriya against Tomura, and when the young hero finally arrives and sees what’s happened, all bets are off—Midoriya’s ready to face his deadly rival!',
        '2024-03-05',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/my-hero-academia-vol-37.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        107,
        'My Hero Academia, Vol. 38: Hopes',
        'Kohei Horikoshi',
        'Adventure, Science Fantasy, Superhero',
        'In the desperate battle with All For One and his minions, the U.A. students are pushing themselves to their absolute limits. Everywhere, the villains have the upper hand. As the floating U.A. island falls out of the sky, Ochaco and Asui fight Himiko Toga, and Midoriya squares off with Tomura. All For One’s new form appears all but unstoppable, and if he reaches Tomura, all is lost. But one hero stands in his way...',
        '2024-06-04',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/my-hero-academia-vol-38.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        107,
        'My Hero Academia, Vol. 39: Battle Without A Quirk',
        'Kohei Horikoshi',
        'Adventure, Science Fantasy, Superhero',
        'Endeavor and Dabi clash as the villain reaches critical mass, but Endeavor’s path to victory may also lead to his own destruction. Elsewhere, Ochaco tries to talk Himiko Toga down. She’ll have to find something inside Toga to appeal to before it’s too late. Both of these battles circle the main event—All Might versus All For One—in a showdown that’s been a long time coming. But All Might is a shadow of his former self—can he still go the distance?',
        '2024-10-01',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/my-hero-academia-vol-39.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        107,
        'My Hero Academia, Vol. 40: The End of an Era, and...',
        'Kohei Horikoshi',
        'Adventure, Science Fantasy, Superhero',
        'Only one man is walking away from the epic rematch between All Might and All For One. All Might’s superpowers may be long gone, but he’s no less of a superhero as he throws everything he’s got at the diabolical mastermind. Meanwhile, All For One wants nothing more than to reach Tomura—his ideal vessel. With the whole world watching and All Might hanging on by his fingernails, one young protégé of his might have to step up to save the day.',
        '2025-02-11',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/my-hero-academia-vol-40.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        108,
        'Dragon Ball, Vol. 1: The Monkey King',
        'Akira Toriyama',
        'Adventure, Fantasy Comedy, Martial Arts',
        'Before there was Dragon Ball Z, there was Akira Toriyama''s action epic Dragon Ball, starring the younger version of Son Goku and all the other Dragon Ball Z heroes! Meet a naive young monkey-tailed boy named Goku, whose quiet life changes when he meets Bulma, a girl who is on a quest to collect seven "Dragon Balls." If she gathers them all, an incredibly powerful dragon will appear and grant her one wish. But the precious orbs are scattered all over the world, and Bulma needs Goku''s help (and his super-strength)! With a magic staff for a weapon and a flying cloud for a ride, Goku sets out on the adventure of a lifetime...',
        '1985-09-10',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/dragon-ball-vol-1.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        108,
        'Dragon Ball, Vol. 2: Wish Upon a Dragon',
        'Akira Toriyama',
        'Adventure, Fantasy Comedy, Martial Arts',
        'With the (reluctant) help of the shapeshifting pig Oolong, Goku and Bulma have found almost all the Dragon Balls they need to get their wish! To get the sixth Dragon Ball, the fearsome Ox King sends Goku on a mission: to find Kame-Sen''nin, the Turtle Hermit, whose mighty powers can put out the raging fires of Fry-Pan Mountain! But the sleazy old martial artist might just make it more trouble than it''s worth! Then, with the bandits Yamcha and Pu''ar on their trail, our heroes continue their quest for the seventh and final Dragon Ball. But can they get it from little Emperor Pilaf, who wants to use his wish to rule the world?!!',
        '1986-01-10',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/dragon-ball-vol-2.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        108,
        'Dragon Ball, Vol. 3: The Training of Kame-Sen''nin',
        'Akira Toriyama',
        'Adventure, Fantasy Comedy, Martial Arts',
        'With the Dragon Balls gone and Bulma''s summer vacation over, Goku goes to the remote house of the Turtle Hermit, Kame-Sen''nin, to be trained in the martial arts. There, the girl-ogling old master promises to teach Goku everything he knows...and prepare him for the Tenka''ichi Budôkai, the great tournament to determine the Strongest Fighter in the World! But Goku''s fellow student, the Shaolin monk Kuririn, isn''t above cheating to be the best. Can the two of them get along as they undergo the strangest martial arts training ever?',
        '1986-06-10',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/dragon-ball-vol-3.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        108,
        'Dragon Ball, Vol. 4: Strongest Under the Heavens',
        'Akira Toriyama',
        'Adventure, Fantasy Comedy, Martial Arts',
        'Goku has made it to the Tenka''ichi Budôkai, the world''s #1 martial arts tournament...but even the training of the martial arts master Kame-Sen''nin hasn''t prepared him for this! Only seven finalists remain. Will the champion be Goku? His fellow student Kuririn? Yamcha, master of the "Fist of the Wolf Fang"? Fighting woman Ran Fuan? Giran, a rubbery monster who''s part dinasaur? Namu, an Indian mystic? Or Jackie Chun, the mysterious old man who may be the toughest fighter of all? There can be only one winner in the wildest, craziest battle ever!',
        '1986-10-09',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/dragon-ball-vol-4.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        108,
        'Dragon Ball, Vol. 5: The Red Ribbon Army',
        'Akira Toriyama',
        'Adventure, Fantasy Comedy, Martial Arts',
        'In the final round of the "Strongest under the Heavens" martial arts competition, it''s down to Goku vs. Jackie Chun, the mysterious old man who''s as powerful as Kame-Sen''nin himself! Will the audience survive the confrontation? After the smoke clears, Goku jumps on his flying cloud and returns to his quest to find the seven Dragon Balls, but now he''s not the only one looking for them. The evil Red Ribbon Army wants the Dragon Balls for themselves, and to stop their plans, Goku must go around the world--and survive the six deadly floors of Colonel White''s fortress, Muscle Tower!',
        '1987-01-09',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/dragon-ball-vol-5.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        108,
        'Dragon Ball, Vol. 6: Bulma Returns!',
        'Akira Toriyama',
        'Adventure, Fantasy Comedy, Martial Arts',
        'In the frozen north, Goku''s one-man fight against the Red Ribbon Army continues as he storms the perilous Muscle Tower! Can he defeat General White''s squad of ninjas, cyborgs, and worse, and save the peaceful people of Jingle Village from their oppressors? Then, Gorku travels to the City of the West to visit his old friend Bulma, who joins him on his quest, bringing her latest inventions. Their quest for the next Dragon Ball takes them around the world to a jungle island in the South Seas...but to get THIS Dragon Ball they''ll have to go through General Blue!',
        '1987-03-10',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/dragon-ball-vol-6.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        108,
        'Dragon Ball, Vol. 7: General Blue and the Pirate Treasure',
        'Akira Toriyama',
        'Adventure, Fantasy Comedy, Martial Arts',
        'Only Goku, Bulma and Kuririn stand between the Red Ribbon Army and the seven Dragon Balls which can grant any wish in the world! Using a submarine loaned by Kame-Sen''nin, the heroic trio explores a pirate''s undersea cave in search of the next Dragon Ball, but gun-toting bad guys are on their tail! Now they must face not only perilous pirate traps but the sinister General Blue, a martial artist with powers even Goku doesn''t have! Can they escape the cave alive? As the battle continues, Goku and General Blue go to Penguin Village, the home of the weird scientist Dr. Slump and one of the strangest places on Earth!',
        '1987-05-08',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/dragon-ball-vol-7.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        108,
        'Dragon Ball, Vol. 8: Taopaipai and Master Karin',
        'Akira Toriyama',
        'Adventure, Fantasy Comedy, Martial Arts',
        'Tired of losing their best operatives to Son Goku, the commanders of the Red Ribbon Army hire Taopaipai, the world''s greatest assassin, to "take care" of him permanently! To have a chance of defeating this new opponent, Goku must climb the miles-high Karin Tower, where a mysterious hermit guards a jug of magic water which will grant the one who drinks it super strength. And while Goku struggles to get the magic water, time is running out...because Commander Red only needs two more Dragon Balls to make his deepest, darkest wishes come true!',
        '1987-07-10',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/dragon-ball-vol-8.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        108,
        'Dragon Ball, Vol. 9: Test of the All-Seeing Crone',
        'Akira Toriyama',
        'Adventure, Fantasy Comedy, Martial Arts',
        'Having defeated the Red Ribbon Army single-handedly and taken their Dragon Balls, Goku finds that one is still missing! To locate it, he goes to the palace of the All-Seeing Crone, Baba Uranai, who can find anything in the world...for a price! The crone agrees to find the Dragon Ball for free if Goku and his friends--Yamcha, Pu''ar, Kuririn and Upa--can best her five supernatural champions in one-on-one combat. but even if they can beat Dracula, the Mummy, and the Devil, the final challenger just might give Goku the shock of his life!',
        '1987-09-10',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/dragon-ball-vol-9.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        108,
        'Dragon Ball, Vol. 10: Return To The Tournament',
        'Akira Toriyama',
        'Adventure, Fantasy Comedy, Martial Arts',
        'Goku needs just one more Dragon Ball to wish Upa''s father back to life...but the Ball is in the hands of an old enemy! Then, Goku and his friends part ways, promising to meet again in three years at the Tenka''ichi Budôkai, the "Strongest-Under-the-Heavens" Martial Arts Tournament. But this time the competition is stronger than ever: Tenshinhan and Chaozu, the deadly disciples of Tsuru-Sen''nin, the Crane Hermit! Will Kame-Sen''nin''s turtle-style kung fu beat crane style? Or will their strange new opponents be triumphant?',
        '1987-11-10',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/dragon-ball-vol-10.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        108,
        'Dragon Ball, Vol. 11: The Eyes of Tenshinhan',
        'Akira Toriyama',
        'Adventure, Fantasy Comedy, Martial Arts',
        'The Tenka''ichi Budôkai is heating up, and there can only be one winner! Last tournament''s champion Jackie Chun goes up against three-eyed "Crane School" kung fu master Tenshinhan! Then, it''s the long-awaited match between former classmates Goku and Kuririn--and guess who has some tricks up his sleeve! But Tenshinhan isn''t just fighting to win, he''s carrying out a deadly grudge--to avenge his master, the Crane Hermit, whose brother was killed by Goku. It all comes down to a final round so devastating the battlefield itself might not survive intact--let alone the spectators!',
        '1988-02-10',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/dragon-ball-vol-11.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        108,
        'Dragon Ball, Vol. 12: The Demon King Piccolo',
        'Akira Toriyama',
        'Adventure, Fantasy Comedy, Martial Arts',
        'When Kuririn is killed by a lizard-like monster, Goku goes in search of the culprit and finds his most terrifying enemy yet: the evil Demon King Piccolo! Freed after centuries of imprisonment, Piccolo sends waves of monsters on a mission to find the Dragon Balls and destroy any martial artists who might oppose him. With his flying cloud destroyed, Goku finds himself lost in the jungle where he meets an unlikely new ally. Meanwhile, Kame-Sen''nin prepares a last-ditch plan to defeat Piccolo... but at what cost?',
        '1988-04-08',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/dragon-ball-vol-12.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        108,
        'Dragon Ball, Vol. 13: Piccolo Conquers the Earth',
        'Akira Toriyama',
        'Adventure, Fantasy Comedy, Martial Arts',
        'With a wish on the Dragon Balls, Piccolo restores his youth, becoming more powerful than ever! Flying to the palace of the King of the World, he announces that he is the new King, and broadcasts his reign of terror on international TV!Only Tenshinhan and Goku have a chance to stop Piccolo: Tenshinhan by mastering a martial arts move that can kill the one who uses it, and Goku by drinking a magic potion that might make him stronger--or kill him too! Two heroes risk death to save the planet--and meanwhile, Yajirobe eats too much and gets sick!',
        '1988-06-10',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/dragon-ball-vol-13.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        108,
        'Dragon Ball, Vol. 14: Heaven and Earth',
        'Akira Toriyama',
        'Adventure, Fantasy Comedy, Martial Arts',
        'Goku is the world''s only hope--the only being on Earth capable of fighting Piccolo, the Great Demon King! But the city-demolishing battle ends with Piccolo birthing a younger, even tougher version of himself, who will return in three years time to finish the destruction wrought by his father! In search of a way to defeat the new Piccolo, Goku''s gaze turns skyward--to the heavenly realm of Kami-sama, creator of the Dragon Balls, deity of the Dragon Ball world. But Piccolo and Kami-sama share a shocking secret...',
        '1988-08-10',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/dragon-ball-vol-14.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        108,
        'Dragon Ball, Vol. 15: The Titanic Tournament',
        'Akira Toriyama',
        'Adventure, Fantasy Comedy, Martial Arts',
        'It''s the "Strongest Under the Heavens" martial arts tournament, and the world''s greatest fighters have gathered! But Kuririn, Goku, Tenshinhan and Yamcha face mighty enemies. Taopaipai the assassin has returned as a cyborg--and Goku and Tenshinhan are on his hit list! A mysterious young woman has a grudge against Goku. The only "mystery" about bumbling salaryman Shen is how he made it to the final rounds. And the last contestant is the new and improved Piccolo, for whom the championship is just a stepping stone to take over the world...',
        '1988-12-06',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/dragon-ball-vol-15.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        108,
        'Dragon Ball, Vol. 16: Goku vs. Piccolo',
        'Akira Toriyama',
        'Adventure, Fantasy Comedy, Martial Arts',
        'As the "Strongest Under the Heavens" martial arts tournament draws to a close, only Goku, Piccolo, and Shen--the disguised Kami-sama--remain! But even a god is no match for Piccolo''s new powers, and soon Goku finds himself fighting...alone... in a battle which will decide not just who is strongest, but who or what will rule the world! The audience flees for their lives as the struggle shakes the heavens apart in the gripping conclusion of Akira Toriyama''s Dragon Ball!',
        '1989-02-10',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/dragon-ball-vol-16.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        109,
        'Bleach, Vol. 1: Strawberry and the Soul Reapers',
        'Tite Kubo',
        'Adventure, Martial Arts, Supernatural',
        'Ichigo Kurosaki has always been able to see ghosts, but this ability doesn''t change his life nearly as much as his close encounter with Rukia Kuchiki, a Soul Reaper and member of the mysterious Soul Society. While fighting a Hollow, an evil spirit that preys on humans who display psychic energy, Rukia attempts to lend Ichigo some of her powers so that he can save his family; but much to her surprise, Ichigo absorbs every last drop of her energy. Now a full-fledged Soul Reaper himself, Ichigo quickly learns that the world he inhabits is one full of dangerous spirits and, along with Rukia--who is slowly regaining her powers--it''s Ichigo''s job to protect the innocent from Hollows and help the spirits themselves find peace.',
        '2004-06-01',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/bleach-vol-1.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        109,
        'Bleach, Vol. 2: Goodbye Parakeet, Good Night My Sister',
        'Tite Kubo',
        'Adventure, Martial Arts, Supernatural',
        'Immediately after checking into the Kurosaki Clinic with a mysterious scar on his back, the muscle-bound Chad goes AWOL. Accompanying Chad is a talking parakeet imbued with the soul of a young boy named Yûichi. It doesn''t take newbie Soul Reaper Ichigo Kurosaki long to surmise that a Hollow must be involved--the strongest spirit he''s faced to date. Ichigo is about to discover that not every soul is bound for the Soul Society, especially if it''s tainted with innocent blood.',
        '2004-08-03',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/bleach-vol-2.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        109,
        'Bleach, Vol. 3: Memories in the Rain',
        'Tite Kubo',
        'Adventure, Martial Arts, Supernatural',
        'Ichigo Kurosaki was a little boy when his mother passed away. One rainy day, Ichigo, whose ability to see the undead is a blessing and a curse, tried to stop a young girl from drowning in a nearby river. His mother, Masaki, ran after them, frantically trying to rescue her only son. Then everything went black, and Ichigo awoke only to discover his mother dead and the little girl gone.
	It''s the anniversary of Masaki''s death, and the entire Kurosaki clan, along with former Soul Reaper Rukia Kuchiki, head to the cemetery to pay their respects. Sleeping demons rarely ever stay still and pretty soon Ichigo confronts the Grand Fisher, the Hollow that may be responsible for his mother''s demise.',
        '2004-10-12',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/bleach-vol-3.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        109,
        'Bleach, Vol. 4: Quincy Archer Hates You',
        'Tite Kubo',
        'Adventure, Martial Arts, Supernatural',
        'A new reality-show craze is sweeping the nation, garnering legions of screaming fans (the majority of them being teenaged girls). But this program comes with a supernatural twist--the host, a media-savvy spiritualist, travels to local hotspots and performs exorcisms, live on national TV! Surly Soul Reaper Ichigo Kurosaki has his doubts about this primetime prima donna, and his assumptions are about to be put to the test--the show is heading straight for his neighborhood! What effect will this unprovoked media presence have on the fragile balance between Earth and the spirit world?',
        '2004-12-07',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/bleach-vol-4.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        109,
        'Bleach, Vol. 5: Right Arm of the Giant',
        'Tite Kubo',
        'Adventure, Martial Arts, Supernatural',
        'Ichigo Kurosaki thought that Soul Reapers were the only ones hunting Hollows, but he was wrong. Enter Uryû Ishida, a Quincy, and possibly the last member of a powerful clan that died out over 200 years ago. Unlike Soul Reapers who strive to cleanse Hollows of their sins and send them to the Soul Society, Quincies adopt a more direct approach--they kill Hollows without hesitation. To demonstrate the supremacy of the Quincies'' ways, Uryû challenges Ichigo to a contest--bait is spread around the city, attracting a large number of unstable Hollows. Whoever defeats the most wins, regardless of the danger. Also, Orihime and Chad, confronted with a host of Hollows terrorizing their friends, awaken to their own psychic abilities. Who is the strongest?',
        '2005-02-01',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/bleach-vol-5.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        109,
        'Bleach, Vol. 6: The Death Trilogy Overture',
        'Tite Kubo',
        'Adventure, Martial Arts, Supernatural',
        'Ichigo Kurosaki may not know this, but the world he lives in is one predicated on balance--between the living and the dead, between everyday life and the Soul Society. Soul Reapers aren''t merely fighting Hollows, they are charged with the grand task of equalizing the balance between this life and the next. Naturally, if too much energy is channeled to one side, really bad things will happen--just as they''re happening now! Ichigo and Uryû''s competition inadvertently results in generating a leviathan of a Hollow whose sheer size is capable of tearing the Soul Reaper''s delicately constructed balance to ribbons.',
        '2005-04-05',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/bleach-vol-6.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        109,
        'Bleach, Vol. 7: The Broken Coda',
        'Tite Kubo',
        'Adventure, Martial Arts, Supernatural',
        'Rukia Kuchiki, the ex-Soul Reaper responsible for Ichigo''s transformation, is on the lam. Her brethren at the Soul Society are quite displeased with the fact that she transferred the powers of a Soul Reaper to a human and have dispatched two of their strongest agents to neutralize the situation. Their mission is twofold: to return Rukia to the Soul Society so that she may pay for her crime and to deal with Ichigo--permanently. But an unlikely third party is standing in their way: Uryû Ishida, the Quincy!',
        '2005-05-31',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/bleach-vol-7.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        109,
        'Bleach, Vol. 8: The Blade and Me',
        'Tite Kubo',
        'Adventure, Martial Arts, Supernatural',
        'Ichigo knows that to retrieve Rukia from the Soul Society, he''ll have to enter that world himself. But his fight with Rukia''s brother Byakuya showed, in no uncertain terms, that Ichigo still has a great deal of rigorous study and training ahead of him. Deep beneath Kisuke''s Urahara Shoten, Ichigo practices his fighting and hones his spiritual energies, and now he must face the most daunting challenge of all: prevent his Chain of Fate from consuming itself, or be forever transformed into a soul-devouring Hollow!',
        '2005-08-02',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/bleach-vol-8.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        109,
        'Bleach, Vol. 9: Fourteen Days for Conspiracy',
        'Tite Kubo',
        'Adventure, Martial Arts, Supernatural',
        'The race to save Rukia from the Soul Society is officially on, and Ichigo and company have come to their first roadblock, a very, very big roadblock. Jindanbô, the monstrous, fez-sporting gatekeeper hasn''t let a single soul enter the Western Gate he guards in over 300 years, and he isn''t about to change his mind about i...',
        '2005-10-10',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/bleach-vol-9.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        109,
        'Bleach, Vol. 10: Tattoo on the Sky',
        'Tite Kubo',
        'Adventure, Martial Arts, Supernatural',
        'With the help of Kûkaku--a one-armed explosives expert and old friend of the mysterious talking cat Yoruichi--Ichigo and crew are one step closer to infiltrating the Soul Society and rescuing their friend Rukia before she is executed. For Kûkaku''s plan to work, Ichigo must control his enormous reservoir of spiritual energy--and there''s no telling how much collateral damage this will cause. Meanwhile, the Soul Society hasn''t been twiddling their collective thumbs, and quickly dispatches a delegation of captains to give the unwanted visitors the rudest of welcomings imaginable.',
        '2005-12-06',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/bleach-vol-10.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        109,
        'Bleach, Vol. 11: A Star and a Stray Dog',
        'Tite Kubo',
        'Adventure, Martial Arts, Supernatural',
        'Ichigo successfully defeats Ikkaku of the Eleventh Company and is rewarded with a valuable piece of information--the location of where Rukia is being detained as she awaits execution. However, Ichigo''s companion, the pyrotechnics-wielding Ganju, is having a much harder time with his Soul Reaper opponent. Meanwhile, Orihime and Uryû confront the younger brother of the gargantuan gatekeeper whom Ichigo defeated a little while ago. It''s time for Uryû to put all his training to the test and prove to everyone (and himself) how much more powerful he has become.',
        '2006-02-07',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/bleach-vol-11.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        109,
        'Bleach, Vol. 12: Flower on the Precipice',
        'Tite Kubo',
        'Adventure, Martial Arts, Supernatural',
        'With reports of powerful intruders defeating a number of assistant captains, the inner sanctum of the Soul Society--the Seireitei, the home of the Soul Reapers--is put on a state of high alert. Matters are further compounded by the mysterious death of a prominent captain. Is his death a cover-up to prevent a valuable secret from being exposed? Meanwhile, Ichigo confronts Kenpachi Zaraki, captain of the eleventh company, and by far the most brutal fighter in the Seireitei!',
        '2006-04-04',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/bleach-vol-12.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        109,
        'Bleach, Vol. 13: The Undead',
        'Tite Kubo',
        'Adventure, Martial Arts, Supernatural',
        'Chad has stormed his way into the heart of the Soul Society, only to meet his match in Captain Kyôraku. Meanwhile, Ichigo struggles in his battle against Kenpachi Zaraki, the captain of the 11th company. Although Ichigo succeeds in drawing blood, the secret of Kenpachi''s zanpaku-tô may be his undoing. Before Ichigo realizes it, Kenpachi''s blade has pierced his heart!',
        '2006-06-06',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/bleach-vol-13.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        109,
        'Bleach, Vol. 14: White Tower Rocks',
        'Tite Kubo',
        'Adventure, Martial Arts, Supernatural',
        'Ichigo Kurosaki never asked for the ability to see ghosts--he was born with the gift. When his family is attacked by a Hollow--a malevolent lost soul--Ichigo becomes a Soul Reaper, dedicating his life to protecting the innocent and helping the tortured spirits themselves find peace. Find out why Tite Kubo''s Bleach has become an international manga smash-hit!',
        '2006-08-01',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/bleach-vol-14.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        109,
        'Bleach, Vol. 15: Beginning of the Death of Tomorrow',
        'Tite Kubo',
        'Adventure, Martial Arts, Supernatural',
        'Ichigo Kurosaki never asked for the ability to see ghosts--he was born with the gift. When his family is attacked by a Hollow--a malevolent lost soul--Ichigo becomes a Soul Reaper, dedicating his life to protecting the innocent and helping the tortured spirits themselves find peace. Find out why Tite Kubo''s Bleach has become an international manga smash-hit!',
        '2006-10-03',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/bleach-vol-15.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        109,
        'Bleach, Vol. 16: Knight of Wijnruit',
        'Tite Kubo',
        'Adventure, Martial Arts, Supernatural',
        'Ichigo Kurosaki never asked for the ability to see ghosts--he was born with the gift. When his family is attacked by a Hollow--a malevolent lost soul--Ichigo becomes a Soul Reaper, dedicating his life to protecting the innocent and helping the tortured spirits themselves find peace. Find out why Tite Kubo''s Bleach has become an international manga smash-hit!',
        '2006-12-05',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/bleach-vol-16.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        109,
        'Bleach, Vol. 17: Rosa Rubicundior, Lilio Candidior',
        'Tite Kubo',
        'Adventure, Martial Arts, Supernatural',
        'Ichigo Kurosaki never asked for the ability to see ghosts--he was born with the gift. When his family is attacked by a Hollow--a malevolent lost soul--Ichigo becomes a Soul Reaper, dedicating his life to protecting the innocent and helping the tortured spirits themselves find peace. Find out why Tite Kubo''s Bleach has become an international manga smash-hit!',
        '2007-02-06',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/bleach-vol-17.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        109,
        'Bleach, Vol. 18: The Deathberry Returns',
        'Tite Kubo',
        'Adventure, Martial Arts, Supernatural',
        'Ichigo Kurosaki never asked for the ability to see ghosts--he was born with the gift. When his family is attacked by a Hollow--a malevolent lost soul--Ichigo becomes a Soul Reaper, dedicating his life to protecting the innocent and helping the tortured spirits themselves find peace. Find out why Tite Kubo''s Bleach has become an international manga smash-hit!',
        '2007-04-03',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/bleach-vol-18.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        109,
        'Bleach, Vol. 19: The Black Moon Rising',
        'Tite Kubo',
        'Adventure, Martial Arts, Supernatural',
        'Ichigo Kurosaki never asked for the ability to see ghosts--he was born with the gift. When his family is attacked by a Hollow--a malevolent lost soul--Ichigo becomes a Soul Reaper, dedicating his life to protecting the innocent and helping the tortured spirits themselves find peace. Find out why Tite Kubo''s Bleach has become an international manga smash-hit!',
        '2007-06-05',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/bleach-vol-19.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        109,
        'Bleach, Vol. 20: End of Hypnosis',
        'Tite Kubo',
        'Adventure, Martial Arts, Supernatural',
        'Ichigo Kurosaki never asked for the ability to see ghosts--he was born with the gift. When his family is attacked by a Hollow--a malevolent lost soul--Ichigo becomes a Soul Reaper, dedicating his life to protecting the innocent and helping the tortured spirits themselves find peace. Find out why Tite Kubo''s Bleach has become an international manga smash-hit!',
        '2007-08-07',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/bleach-vol-20.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        109,
        'Bleach, Vol. 21: Be My Family Or Not',
        'Tite Kubo',
        'Adventure, Martial Arts, Supernatural',
        'Ichigo Kurosaki never asked for the ability to see ghosts--he was born with the gift. When his family is attacked by a Hollow--a malevolent lost soul--Ichigo becomes a Soul Reaper, dedicating his life to protecting the innocent and helping the tortured spirits themselves find peace. Find out why Tite Kubo''s Bleach has become an international manga smash-hit!',
        '2008-10-02',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/bleach-vol-21.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        109,
        'Bleach, Vol. 22: Conquistadores',
        'Tite Kubo',
        'Adventure, Martial Arts, Supernatural',
        'Ichigo Kurosaki never asked for the ability to see ghosts--he was born with the gift. When his family is attacked by a Hollow--a malevolent lost soul--Ichigo becomes a Soul Reaper, dedicating his life to protecting the innocent and helping the tortured spirits themselves find peace. Find out why Tite Kubo''s Bleach has become an international manga smash-hit!',
        '2008-02-05',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/bleach-vol-22.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        109,
        'Bleach, Vol. 23: IMala Suerte!',
        'Tite Kubo',
        'Adventure, Martial Arts, Supernatural',
        'Ichigo Kurosaki never asked for the ability to see ghosts--he was born with the gift. When his family is attacked by a Hollow--a malevolent lost soul--Ichigo becomes a Soul Reaper, dedicating his life to protecting the innocent and helping the tortured spirits themselves find peace. Find out why Tite Kubo''s Bleach has become an international manga smash-hit!',
        '2008-06-03',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/bleach-vol-23.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        109,
        'Bleach, Vol. 24: Immanent God Blues',
        'Tite Kubo',
        'Adventure, Martial Arts, Supernatural',
        'Ichigo Kurosaki never asked for the ability to see ghosts--he was born with the gift. When his family is attacked by a Hollow--a malevolent lost soul--Ichigo becomes a Soul Reaper, dedicating his life to protecting the innocent and helping the tortured spirits themselves find peace. Find out why Tite Kubo''s Bleach has become an international manga smash-hit!',
        '2008-09-02',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/bleach-vol-24.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        109,
        'Bleach, Vol. 25: No Shaking Throne',
        'Tite Kubo',
        'Adventure, Martial Arts, Supernatural',
        'Ichigo Kurosaki never asked for the ability to see ghosts--he was born with the gift. When his family is attacked by a Hollow--a malevolent lost soul--Ichigo becomes a Soul Reaper, dedicating his life to protecting the innocent and helping the tortured spirits themselves find peace. Find out why Tite Kubo''s Bleach has become an international manga smash-hit!',
        '2008-12-02',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/bleach-vol-25.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        109,
        'Bleach, Vol. 26: The Mascaron Drive',
        'Tite Kubo',
        'Adventure, Martial Arts, Supernatural',
        'Ichigo Kurosaki never asked for the ability to see ghosts--he was born with the gift. When his family is attacked by a Hollow--a malevolent lost soul--Ichigo becomes a Soul Reaper, dedicating his life to protecting the innocent and helping the tortured spirits themselves find peace. Find out why Tite Kubo''s Bleach has become an international manga smash-hit!',
        '2009-03-03',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/bleach-vol-26.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        109,
        'Bleach, Vol. 27: Goodbye Halcyon Days.',
        'Tite Kubo',
        'Adventure, Martial Arts, Supernatural',
        'Orihime''s return from the Soul Society is interrupted by the Arrancar Ulquiorra, who has a different, terrifying path for her. Using duplicitous tactics, Ulquiorra convinces Orihime to accompany him to Hueco Mundo, which brands her as a traitor in the Soul Society''s eyes and therefore unworthy of rescue. Ichigo refuses to abandon his friend, and sets out to storm Hueco Mundo to set her free! But can he win when the entire world is against him?!',
        '2009-06-02',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/bleach-vol-27.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        109,
        'Bleach, Vol. 28: Baron''s Lecture Full-Course',
        'Tite Kubo',
        'Adventure, Martial Arts, Supernatural',
        'Ichigo Kurosaki never asked for the ability to see ghosts--he was born with the gift. When his family is attacked by a Hollow--a malevolent lost soul--Ichigo becomes a Soul Reaper, dedicating his life to protecting the innocent and helping the tortured spirits themselves find peace. Find out why Tite Kubo''s Bleach has become an international manga smash-hit!',
        '2009-09-01',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/bleach-vol-28.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        109,
        'Bleach, Vol. 29: The Slashing Opera',
        'Tite Kubo',
        'Adventure, Martial Arts, Supernatural',
        'Ichigo Kurosaki never asked for the ability to see ghosts--he was born with the gift. When his family is attacked by a Hollow--a malevolent lost soul--Ichigo becomes a Soul Reaper, dedicating his life to protecting the innocent and helping the tortured spirits themselves find peace. Find out why Tite Kubo''s Bleach has become an international manga smash-hit!',
        '2009-12-01',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/bleach-vol-29.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        109,
        'Bleach, Vol. 30: There Is No Heart Without You',
        'Tite Kubo',
        'Adventure, Martial Arts, Supernatural',
        'Ichigo Kurosaki never asked for the ability to see ghosts--he was born with the gift. When his family is attacked by a Hollow--a malevolent lost soul--Ichigo becomes a Soul Reaper, dedicating his life to protecting the innocent and helping the tortured spirits themselves find peace. Find out why Tite Kubo''s Bleach has become an international manga smash-hit!',
        '2010-03-02',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/bleach-vol-30.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        109,
        'Bleach, Vol. 31: Don''t Kill My Volupture',
        'Tite Kubo',
        'Adventure, Martial Arts, Supernatural',
        'Ichigo Kurosaki never asked for the ability to see ghosts--he was born with the gift. When his family is attacked by a Hollow--a malevolent lost soul--Ichigo becomes a Soul Reaper, dedicating his life to protecting the innocent and helping the tortured spirits themselves find peace. Find out why Tite Kubo''s Bleach has become an international manga smash-hit!',
        '2010-06-01',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/bleach-vol-31.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        109,
        'Bleach, Vol. 32: Howling',
        'Tite Kubo',
        'Adventure, Martial Arts, Supernatural',
        'After healing Ichigo''s terrible wounds so that he can face the diabolic Grimmjow at full strength, Orihime must watch from the sidelines as the two battle. Orihime tries to convince herself that Ichigo will be all right, but she can''t help but be worried about him. And when Grimmjow taunts Ichigo into releasing his Hollow self, her confidence in her friend begins to waver. Has their time in the realm of the Hollows changed them both too much?',
        '2010-09-01',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/bleach-vol-32.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        109,
        'Bleach, Vol. 33: The Bad Joke',
        'Tite Kubo',
        'Adventure, Martial Arts, Supernatural',
        'Ichigo Kurosaki never asked for the ability to see ghosts--he was born with the gift. When his family is attacked by a Hollow--a malevolent lost soul--Ichigo becomes a Soul Reaper, dedicating his life to protecting the innocent and helping the tortured spirits themselves find peace. Find out why Tite Kubo''s Bleach has become an international manga smash-hit!',
        '2010-12-07',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/bleach-vol-33.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        109,
        'Bleach, Vol. 34: King of the Kill',
        'Tite Kubo',
        'Adventure, Martial Arts, Supernatural',
        'Ichigo Kurosaki never asked for the ability to see ghosts--he was born with the gift. When his family is attacked by a Hollow--a malevolent lost soul--Ichigo becomes a Soul Reaper, dedicating his life to protecting the innocent and helping the tortured spirits themselves find peace. Find out why Tite Kubo''s Bleach has become an international manga smash-hit!',
        '2011-03-01',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/bleach-vol-34.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        109,
        'Bleach, Vol. 35: Higher Than the Moon',
        'Tite Kubo',
        'Adventure, Martial Arts, Supernatural',
        'Ichigo Kurosaki never asked for the ability to see ghosts--he was born with the gift. When his family is attacked by a Hollow--a malevolent lost soul--Ichigo becomes a Soul Reaper, dedicating his life to protecting the innocent and helping the tortured spirits themselves find peace. Find out why Tite Kubo''s Bleach has become an international manga smash-hit!',
        '2011-06-07',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/bleach-vol-35.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        109,
        'Bleach, Vol. 36: Turn Back the Pendulum',
        'Tite Kubo',
        'Adventure, Martial Arts, Supernatural',
        'Ichigo Kurosaki never asked for the ability to see ghosts--he was born with the gift. When his family is attacked by a Hollow--a malevolent lost soul--Ichigo becomes a Soul Reaper, dedicating his life to protecting the innocent and helping the tortured spirits themselves find peace. Find out why Tite Kubo''s Bleach has become an international manga smash-hit!',
        '2011-09-06',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/bleach-vol-36.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        109,
        'Bleach, Vol. 37: Beauty Is So Solitary',
        'Tite Kubo',
        'Adventure, Martial Arts, Supernatural',
        'Ichigo Kurosaki never asked for the ability to see ghosts--he was born with the gift. When his family is attacked by a Hollow--a malevolent lost soul--Ichigo becomes a Soul Reaper, dedicating his life to protecting the innocent and helping the tortured spirits themselves find peace. Find out why Tite Kubo''s Bleach has become an international manga smash-hit!',
        '2011-12-06',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/bleach-vol-37.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        109,
        'Bleach, Vol. 38: Fear for Fight',
        'Tite Kubo',
        'Adventure, Martial Arts, Supernatural',
        'Ichigo Kurosaki never asked for the ability to see ghosts--he was born with the gift. When his family is attacked by a Hollow--a malevolent lost soul--Ichigo becomes a Soul Reaper, dedicating his life to protecting the innocent and helping the tortured spirits themselves find peace. Find out why Tite Kubo''s Bleach has become an international manga smash-hit!',
        '2012-02-07',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/bleach-vol-38.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        109,
        'Bleach, Vol. 39: El Verdugo',
        'Tite Kubo',
        'Adventure, Martial Arts, Supernatural',
        'Ichigo Kurosaki never asked for the ability to see ghosts--he was born with the gift. When his family is attacked by a Hollow--a malevolent lost soul--Ichigo becomes a Soul Reaper, dedicating his life to protecting the innocent and helping the tortured spirits themselves find peace. Find out why Tite Kubo''s Bleach has become an international manga smash-hit!',
        '2012-04-03',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/bleach-vol-39.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        109,
        'Bleach, Vol. 40: The Lust',
        'Tite Kubo',
        'Adventure, Martial Arts, Supernatural',
        'Ichigo Kurosaki never asked for the ability to see ghosts--he was born with the gift. When his family is attacked by a Hollow--a malevolent lost soul--Ichigo becomes a Soul Reaper, dedicating his life to protecting the innocent and helping the tortured spirits themselves find peace. Find out why Tite Kubo''s Bleach has become an international manga smash-hit!',
        '2012-06-05',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/bleach-vol-40.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        109,
        'Bleach, Vol. 41: Heart',
        'Tite Kubo',
        'Adventure, Martial Arts, Supernatural',
        'Ichigo Kurosaki never asked for the ability to see ghosts--he was born with the gift. When his family is attacked by a Hollow--a malevolent lost soul--Ichigo becomes a Soul Reaper, dedicating his life to protecting the innocent and helping the tortured spirits themselves find peace. Find out why Tite Kubo''s Bleach has become an international manga smash-hit!',
        '2012-06-05',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/bleach-vol-41.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        109,
        'Bleach, Vol. 42: Shock of the Queen',
        'Tite Kubo',
        'Adventure, Martial Arts, Supernatural',
        'Ichigo Kurosaki never asked for the ability to see ghosts--he was born with the gift. When his family is attacked by a Hollow--a malevolent lost soul--Ichigo becomes a Soul Reaper, dedicating his life to protecting the innocent and helping the tortured spirits themselves find peace. Find out why Tite Kubo''s Bleach has become an international manga smash-hit!',
        '2012-07-03',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/bleach-vol-42.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        109,
        'Bleach, Vol. 43: Kingdom of Hollows',
        'Tite Kubo',
        'Adventure, Martial Arts, Supernatural',
        'Ichigo Kurosaki never asked for the ability to see ghosts--he was born with the gift. When his family is attacked by a Hollow--a malevolent lost soul--Ichigo becomes a Soul Reaper, dedicating his life to protecting the innocent and helping the tortured spirits themselves find peace. Find out why Tite Kubo''s Bleach has become an international manga smash-hit!',
        '2012-07-03',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/bleach-vol-43.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        109,
        'Bleach, Vol. 44: Vice It',
        'Tite Kubo',
        'Adventure, Martial Arts, Supernatural',
        'Ichigo Kurosaki never asked for the ability to see ghosts--he was born with the gift. When his family is attacked by a Hollow--a malevolent lost soul--Ichigo becomes a Soul Reaper, dedicating his life to protecting the innocent and helping the tortured spirits themselves find peace. Find out why Tite Kubo''s Bleach has become an international manga smash-hit!',
        '2012-08-07',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/bleach-vol-44.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        109,
        'Bleach, Vol. 45: The Burnout Inferno',
        'Tite Kubo',
        'Adventure, Martial Arts, Supernatural',
        'Ichigo Kurosaki never asked for the ability to see ghosts--he was born with the gift. When his family is attacked by a Hollow--a malevolent lost soul--Ichigo becomes a Soul Reaper, dedicating his life to protecting the innocent and helping the tortured spirits themselves find peace. Find out why Tite Kubo''s Bleach has become an international manga smash-hit!',
        '2012-08-07',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/bleach-vol-45.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        109,
        'Bleach, Vol. 46: Back from Blind',
        'Tite Kubo',
        'Adventure, Martial Arts, Supernatural',
        'Ichigo Kurosaki never asked for the ability to see ghosts--he was born with the gift. When his family is attacked by a Hollow--a malevolent lost soul--Ichigo becomes a Soul Reaper, dedicating his life to protecting the innocent and helping the tortured spirits themselves find peace. Find out why Tite Kubo''s Bleach has become an international manga smash-hit!',
        '2012-09-04',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/bleach-vol-46.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        109,
        'Bleach, Vol. 47: End of the Chrysalis Age',
        'Tite Kubo',
        'Adventure, Martial Arts, Supernatural',
        'Ichigo Kurosaki never asked for the ability to see ghosts--he was born with the gift. When his family is attacked by a Hollow--a malevolent lost soul--Ichigo becomes a Soul Reaper, dedicating his life to protecting the innocent and helping the tortured spirits themselves find peace. Find out why Tite Kubo''s Bleach has become an international manga smash-hit!',
        '2012-09-04',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/bleach-vol-47.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        109,
        'Bleach, Vol. 48: God is Dead',
        'Tite Kubo',
        'Adventure, Martial Arts, Supernatural',
        'Ichigo Kurosaki never asked for the ability to see ghosts--he was born with the gift. When his family is attacked by a Hollow--a malevolent lost soul--Ichigo becomes a Soul Reaper, dedicating his life to protecting the innocent and helping the tortured spirits themselves find peace. Find out why Tite Kubo''s Bleach has become an international manga smash-hit!',
        '2012-10-02',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/bleach-vol-48.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        109,
        'Bleach, Vol. 49: The Lost Agent',
        'Tite Kubo',
        'Adventure, Martial Arts, Supernatural',
        'Ichigo Kurosaki never asked for the ability to see ghosts--he was born with the gift. When his family is attacked by a Hollow--a malevolent lost soul--Ichigo becomes a Soul Reaper, dedicating his life to protecting the innocent and helping the tortured spirits themselves find peace. Find out why Tite Kubo''s Bleach has become an international manga smash-hit!',
        '2012-10-02',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/bleach-vol-49.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        109,
        'Bleach, Vol. 50: The Six Fullbringers',
        'Tite Kubo',
        'Adventure, Martial Arts, Supernatural',
        'Ichigo Kurosaki never asked for the ability to see ghosts--he was born with the gift. When his family is attacked by a Hollow--a malevolent lost soul--Ichigo becomes a Soul Reaper, dedicating his life to protecting the innocent and helping the tortured spirits themselves find peace. Find out why Tite Kubo''s Bleach has become an international manga smash-hit!',
        '2012-11-06',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/bleach-vol-50.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        109,
        'Bleach, Vol. 51: Love Me Bitterly, Loth Me Sweetly',
        'Tite Kubo',
        'Adventure, Martial Arts, Supernatural',
        'Ichigo Kurosaki never asked for the ability to see ghosts--he was born with the gift. When his family is attacked by a Hollow--a malevolent lost soul--Ichigo becomes a Soul Reaper, dedicating his life to protecting the innocent and helping the tortured spirits themselves find peace. Find out why Tite Kubo''s Bleach has become an international manga smash-hit!',
        '2012-11-06',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/bleach-vol-51.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        109,
        'Bleach, Vol. 52: End of Bond',
        'Tite Kubo',
        'Adventure, Martial Arts, Supernatural',
        'Ichigo continues his training to master Fullbring and hopefully regain his lost Soul Reaper powers. But as Ichigo gets closer, Ginjo makes a startling move. Can Ginjo truly be trusted? And what lies ahead for Ichigo when he finally regains his powers...?',
        '2012-12-04',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/bleach-vol-52.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        109,
        'Bleach, Vol. 53: The Deathberry Returns 2 ',
        'Tite Kubo',
        'Adventure, Martial Arts, Supernatural',
        'Ichigo Kurosaki never asked for the ability to see ghosts--he was born with the gift. When his family is attacked by a Hollow--a malevolent lost soul--Ichigo becomes a Soul Reaper, dedicating his life to protecting the innocent and helping the tortured spirits themselves find peace. Find out why Tite Kubo''s Bleach has become an international manga smash-hit!',
        '2012-12-04',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/bleach-vol-53.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        109,
        'Bleach, Vol. 54: Goodbye to Our Xcution',
        'Tite Kubo',
        'Adventure, Martial Arts, Supernatural',
        'Ichigo Kurosaki never asked for the ability to see ghosts--he was born with the gift. When his family is attacked by a Hollow--a malevolent lost soul--Ichigo becomes a Soul Reaper, dedicating his life to protecting the innocent and helping the tortured spirits themselves find peace. Find out why Tite Kubo''s Bleach has become an international manga smash-hit!',
        '2013-01-01',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/bleach-vol-54.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        109,
        'Bleach, Vol. 55: The Blood Warfare',
        'Tite Kubo',
        'Adventure, Martial Arts, Supernatural',
        'Ichigo Kurosaki never asked for the ability to see ghosts--he was born with the gift. When his family is attacked by a Hollow--a malevolent lost soul--Ichigo becomes a Soul Reaper, dedicating his life to protecting the innocent and helping the tortured spirits themselves find peace. Find out why Tite Kubo''s Bleach has become an international manga smash-hit!',
        '2013-02-05',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/bleach-vol-55.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        109,
        'Bleach, Vol. 56: March of the Starcross',
        'Tite Kubo',
        'Adventure, Martial Arts, Supernatural',
        'Ichigo Kurosaki never asked for the ability to see ghosts--he was born with the gift. When his family is attacked by a Hollow--a malevolent lost soul--Ichigo becomes a Soul Reaper, dedicating his life to protecting the innocent and helping the tortured spirits themselves find peace. Find out why Tite Kubo''s Bleach has become an international manga smash-hit!',
        '2013-04-02',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/bleach-vol-56.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        109,
        'Bleach, Vol. 57: Out of Bloom',
        'Tite Kubo',
        'Adventure, Martial Arts, Supernatural',
        'Ichigo Kurosaki never asked for the ability to see ghosts--he was born with the gift. When his family is attacked by a Hollow--a malevolent lost soul--Ichigo becomes a Soul Reaper, dedicating his life to protecting the innocent and helping the tortured spirits themselves find peace. Find out why Tite Kubo''s Bleach has become an international manga smash-hit!',
        '2013-07-02',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/bleach-vol-57.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        109,
        'Bleach, Vol. 58: The Fire',
        'Tite Kubo',
        'Adventure, Martial Arts, Supernatural',
        'Ichigo Kurosaki never asked for the ability to see ghosts--he was born with the gift. When his family is attacked by a Hollow--a malevolent lost soul--Ichigo becomes a Soul Reaper, dedicating his life to protecting the innocent and helping the tortured spirits themselves find peace. Find out why Tite Kubo''s Bleach has become an international manga smash-hit!',
        '2013-10-01',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/bleach-vol-58.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        109,
        'Bleach, Vol. 59: The Battle',
        'Tite Kubo',
        'Adventure, Martial Arts, Supernatural',
        'Ichigo Kurosaki never asked for the ability to see ghosts--he was born with the gift. When his family is attacked by a Hollow--a malevolent lost soul--Ichigo becomes a Soul Reaper, dedicating his life to protecting the innocent and helping the tortured spirits themselves find peace. Find out why Tite Kubo''s Bleach has become an international manga smash-hit!',
        '2013-04-02',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/bleach-vol-59.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        109,
        'Bleach, Vol. 60: Everything But the Rain',
        'Tite Kubo',
        'Adventure, Martial Arts, Supernatural',
        'As the rain falls in Karakura Town, Isshin faces off against a mysterious Black Hollow. But when a familiar face joins the fight, Isshin will need all the help he can get. Ichigo’s dark past is revealed, but can he recover from the shock of finally learning the truth?!',
        '2014-04-01',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/bleach-vol-60.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        109,
        'Bleach, Vol. 61: The Last 9 Days',
        'Tite Kubo',
        'Adventure, Martial Arts, Supernatural',
        'After finally learning the truth about his mother and his own connection to the Quincies, Ichigo now faces off against his true Zanpakuto. Meanwhile, the Vandenreich prepares its final plans as Uryu’s role becomes clearer. The world’s last nine days now begin...',
        '2014-08-05',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/bleach-vol-61.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        109,
        'Bleach, Vol. 62: Heart of Wolf',
        'Tite Kubo',
        'Adventure, Martial Arts, Supernatural',
        'Unable to use their Bankai special abilities, the Soul Reaper captains are at a severe disadvantage against the invading Quincy army. Urahara has a plan to turn the tide of battle, but will it be enough as the Quincies continue their onslaught?!',
        '2014-11-04',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/bleach-vol-62.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        109,
        'Bleach, Vol. 63: Hear, Fear, Here',
        'Tite Kubo',
        'Adventure, Martial Arts, Supernatural',
        'Mask De Masculine’s onslaught continues as he takes on multiple Soul Reaper captains at once. However, he may have met his match when Renji makes his appearance. Meanwhile, the secrets behind the Quincy king’s power may finally be revealed.',
        '2015-02-03',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/bleach-vol-63.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        109,
        'Bleach, Vol. 64: Death In Vision',
        'Tite Kubo',
        'Adventure, Martial Arts, Supernatural',
        'As the battle between the Soul Reapers and Quincies continues to heat up, both sides start experiencing casualties. Yachiru now joins the battlefield and prepares to show her true powers for the first time. However, standing in her way is an opponent whose abilities may defy imagination...',
        '2015-07-07',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/bleach-vol-64.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        109,
        'Bleach, Vol. 65: Marching Out the Zombies',
        'Tite Kubo',
        'Adventure, Martial Arts, Supernatural',
        'The war between the Soul Reapers and the Quincies continues as an injured Kenpachi faces off against more Stern Ritters. Can Ichigo arrive in time to save the day again?!',
        '2015-11-03',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/bleach-vol-65.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        109,
        'Bleach, Vol. 66: Sorry I Am Strong',
        'Tite Kubo',
        'Adventure, Martial Arts, Supernatural',
        'With Hitsugaya as her own personal zombie, Gigi continues her attack against the other soul reapers. Does Mayuri have a plan to turn the fight around? Meanwhile, Yhwach and his strongest warriors head toward the royal palace to face off against Squad Zero!',
        '2016-03-01',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/bleach-vol-66.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        109,
        'Bleach, Vol. 67: Black',
        'Tite Kubo',
        'Adventure, Martial Arts, Supernatural',
        'The Soul Reapers of Squad Zero continue their defense of the royal palace as Yhwach''s strongest Quincies reveal their true powers! But when Hyosube, the leader of Squad Zero, joins the fray, will Yhwach be forced into the fight as well?',
        '2016-07-05',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/bleach-vol-67.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        109,
        'Bleach, Vol. 68: The Ordinary Peace',
        'Tite Kubo',
        'Adventure, Martial Arts, Supernatural',
        'With the death of Reio at the hands of the Quincy King Yhwach, the world starts to crumble. Hope seems lost until Ukitake performs a mysterious ceremony to save the Soul Society. Meanwhile, Soul Reaper Captain General Kyoraku has his own plan, but will it mean making a deal with the devil?',
        '2016-11-01',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/bleach-vol-68.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        109,
        'Bleach, Vol. 69: Against the Judgement',
        'Tite Kubo',
        'Adventure, Martial Arts, Supernatural',
        'With the death of Reio at the hands of the Quincy King Yhwach, the world starts to crumble. Soul Reaper Captain General Kyoraku enlists Aizen to help in the war against the Quincies, but is relying on a traitor a wise move? And as Ichigo heads toward Yhwach, he runs into an unexpected figure!',
        '2017-03-07',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/bleach-vol-69.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        109,
        'Bleach, Vol. 70: Friend',
        'Tite Kubo',
        'Adventure, Martial Arts, Supernatural',
        'Jugo and Bazz spent their childhood together, but their paths diverged once they met Yhwach. They now stand against each other as enemies, but what''s truly in their hearts? Meanwhile, Kenpachi and Mayuri face off against the weirdest Quincy yet!',
        '2017-07-04',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/bleach-vol-70.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        109,
        'Bleach, Vol. 71: Baby, Hold Your Hand',
        'Tite Kubo',
        'Adventure, Martial Arts, Supernatural',
        'As Mayuri struggles against the monstrosity that is Pernida, his daughter Nemu joins the battle. For the first time, Nemu disobeys Mayuri''s orders and acts on her own. But will it be her final act? Meanwhile, Kyoraku faces his own demons...',
        '2017-11-07',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/bleach-vol-71.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        109,
        'Bleach, Vol. 72: My Last Words',
        'Tite Kubo',
        'Adventure, Martial Arts, Supernatural',
        'With Kyoraku gravely injured, it''ll be up to his adjutant Nanao to protect him. But can she master her newly revealed sword in time to make a difference? Meanwhile, Uryu''s plans will become clear when he comes face-to-face with Ichigo!',
        '2018-03-06',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/bleach-vol-72.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        109,
        'Bleach, Vol. 73: Battlefield Burning',
        'Tite Kubo',
        'Adventure, Martial Arts, Supernatural',
        'Facing a powerful opponent, the mysterious Kisuke Urahara is forced to reveal his Bankai for the first time. Meanwhile, Ichigo finally makes it to Yhwach’s throne room, but what can he do against an enemy whose power is omnipotence?!',
        '2018-07-03',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/bleach-vol-73.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        109,
        'Bleach, Vol. 74: The Death and the Strawberry',
        'Tite Kubo',
        'Adventure, Martial Arts, Supernatural',
        'The final battle against Yhwach gets under way as Ichigo and his allies reach the Quincy King’s throne room. Can Ichigo put an end to the thousand-year war between the Soul Reapers and Quincies? The emotional conclusion of Bleach is here!',
        '2018-10-02',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/bleach-vol-74.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        110,
        'Death Note, Vol 1: Boredom',
        'Tsugumi Ohba',
        'Mystery, Psychological Thriller, Supernatural Thriller',
        'Light tests the boundaries of the Death Note''s powers as L and the police begin to close in. Luckily Light''s father is the head of the Japanese National Police Agency and leaves vital information about the case lying around the house. With access to his father''s files, Light can keep one step ahead of the authorities. But who is the strange man following him, and how can Light guard against enemies whose names he doesn''t know?',
        '2005-10-10',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/death-note-vol-1.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        110,
        'Death Note, Vol 2: Confluence',
        'Tsugumi Ohba',
        'Mystery, Psychological Thriller, Supernatural Thriller',
        'Light thinks he''s put an end to his troubles with the FBI--by using the Death Note to kill off the FBI agents working the case in Japan! But one of the agents has a fiancée who used to work in the Bureau, and now she''s uncovered information that could lead to Light''s capture. To make matters worse, L has emerged from the shadows to work directly with the task force headed by Light''s father. With people pursuing him from every direction, will Light get caught in the conflux?',
        '2005-11-08',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/death-note-vol-2.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        110,
        'Death Note, Vol 3: Hard Run',
        'Tsugumi Ohba',
        'Mystery, Psychological Thriller, Supernatural Thriller',
        'Light is chafing under L''s extreme surveillance, but even 64 microphones and cameras hidden in his room aren''t enough to stop Light. He steps up the game, but before the battle of wits can really begin, a family emergency distracts him. But even though Light isn''t using the Death Note right now, someone else is! Who''s the new "Kira" in town?',
        '2006-01-03',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/death-note-vol-3.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        110,
        'Death Note, Vol 4: Love',
        'Tsugumi Ohba',
        'Mystery, Psychological Thriller, Supernatural Thriller',
        'With two Kiras on the loose, L asks Light to join the task force and pose as the real Kira in order to catch the copycat. L still suspects Light and figures that this is the perfect excuse to get closer to his quarry. Light agrees to the plan in order to have free access to the task force resources. But when Light manages to contact the new Kira, he discovers that his rival is anything but as expected. Will Light escape from love unscathed?',
        '2006-03-07',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/death-note-vol-4.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        110,
        'Death Note, Vol 5: Whiteout',
        'Tsugumi Ohba',
        'Mystery, Psychological Thriller, Supernatural Thriller',
        'After a week locked up with no one but Ryuk for company, Light is ready to give up his Death Note and all memories of it. Freed from his past actions, Light is convinced he''s innocent. But L is ready to keep Light under lock and key forever, especially since the killings stopped once Light was incarcerated. Then a new wave of Kira crimes hits Japan. Someone else has gotten their hands on a Death Note, and these new deaths aren''t focused on making the world a better place, they''re focused on making money. Big business can be murder, and Kira has gone corporate!',
        '2006-05-02',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/death-note-vol-5.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        110,
        'Death Note, Vol 6: Give-and-Take',
        'Tsugumi Ohba',
        'Mystery, Psychological Thriller, Supernatural Thriller',
        'Although they''ve collected plenty of evidence tying the seven Yotsuba members to the newest Kira, Light, L and the rest of the task force are no closer to discovering which one actually possesses the Death Note. Desperate for some headway, L recruits Misa to infiltrate the group and feed them information calculated to bring Kira into the open. But the Shinigami Rem reveals to Misa who the Kiras really are, and, armed with this knowledge, Misa will do anything to help Light. But what will that mean for L...?',
        '2006-07-05',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/death-note-vol-6.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        110,
        'Death Note, Vol 7: Zero',
        'Tsugumi Ohba',
        'Mystery, Psychological Thriller, Supernatural Thriller',
        'After a high-speed chase, Light and the task force apprehend the newest Kira. Light regains his Death Note and his memories, and the depths of his cunning are revealed as the plans he carefully put in place before going into confinement are slowly unveiled. His masterful manipulation of both humans and Shinigami lead him to the strongest position he''s yet enjoyed. But the glow of his victory is marred when a new threat appears. Can Light withstand a surprise attack on two fronts?',
        '2006-09-05',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/death-note-vol-7.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        110,
        'Death Note, Vol 8: Target',
        'Tsugumi Ohba',
        'Mystery, Psychological Thriller, Supernatural Thriller',
        'Light--working as Kira, the newest member of the NPA intelligence bureau, and L--has nearly succeeded in creating his ideal world. But the years of uncontested victory have made him complacent, and he is unprepared for a new attack close to home. With his younger sister Sayu kidnapped and the NPA''s Death Note demanded as ransom, Light must travel across the world and confront two new adversaries, each with a very different agenda. Will Light''s quick wits be a match for this new challenge, or will he be forced to choose between Kira''s ambitions and his own family''s lives?',
        '2006-11-07',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/death-note-vol-8.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        110,
        'Death Note, Vol 9: Contact',
        'Tsugumi Ohba',
        'Mystery, Psychological Thriller, Supernatural Thriller',
        'Light has always been confident in his ability to outthink everyone, but L''s protégés are proving to be more of a challenge than he anticipated. The more Light mentally maneuvers, the tighter the net around him becomes. And now Near and Mello are working to break the task force apart and expose Kira from within! Light has always held up under pressure in the past, but will the stress of this new line of attack and the strain of maintaining three different personalities be the beginning of his end?',
        '2007-01-02',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/death-note-vol-9.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        110,
        'Death Note, Vol 10: Deletion',
        'Tsugumi Ohba',
        'Mystery, Psychological Thriller, Supernatural Thriller',
        'With Near openly suspecting the new L of being Kira and sowing doubt in the hearts of the task force members, Light is once again forced to pass the Death Note on to another to take the heat off himself. But this time, Kira chooses a disciple from among his true believers. With no way to contact his successor directly, Light must rely on his faithful follower''s adherence to Kira''s goals. Will this newest move bring Light''s ideal world closer to reality? Or will losing control of the Death Note spell Light''s doom?',
        '2007-03-06',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/death-note-vol-10.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        110,
        'Death Note, Vol 11: Kindred Spirits',
        'Tsugumi Ohba',
        'Mystery, Psychological Thriller, Supernatural Thriller',
        'Light''s latest machinations are putting a strain on even his formidable intellect as Near flies to Japan to beard Kira in his den. Near is sure that Light is Kira, but his sense of honor as L''s heir will allow no doubts. He doesn''t want to just stop the Kira murders, he wants to expose Light as the Death Note killer. Light thinks he''s up to the challenge, but will the pressures of his fiancée, his new flame, and his acolyte prove to be fatal distractions?',
        '2007-05-01',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/death-note-vol-11.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        110,
        'Death Note, Vol 12: Finis',
        'Tsugumi Ohba',
        'Mystery, Psychological Thriller, Supernatural Thriller',
        'The battle ends here!',
        '2007-07-03',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/death-note-vol-12.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        111,
        'Tokyo Ghoul, Vol. 1',
        'Sui Ishida',
        'Dark Fantasy, Supernatural Thriller',
        'Shy Ken Kaneki is thrilled to go on a date with the beautiful Rize. But it turns out that she’s only interested in his body—eating it, that is. When a morally questionable rescue transforms him into the first half-human half-Ghoul hybrid, Ken is drawn into the dark and violent world of Ghouls, which exists alongside our own.',
        '2015-06-16',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/tokyo-ghoul-vol-1.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        111,
        'Tokyo Ghoul, Vol. 2',
        'Sui Ishida',
        'Dark Fantasy, Supernatural Thriller',
        'Unable to discard his humanity but equally unable to suppress his Ghoul hunger, Ken finds salvation in the kindness of friendly Ghouls who teach him how to pass as human and eat flesh humanely. But recent upheavals in Ghoul society attract the police like wolves to prey, and they don’t discriminate between conscientious and ravenous Ghouls.',
        '2015-08-18',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/tokyo-ghoul-vol-2.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        111,
        'Tokyo Ghoul, Vol. 3',
        'Sui Ishida',
        'Dark Fantasy, Supernatural Thriller',
        'Kaneki is still trying to get used to his new life when Commission of Counter Ghoul agents Mado and Amon start sniffing around for Hinami. Kaneki and Touka are going to have to get them off her tail and fast. No easy task now that Kaneki’s got to bring humans and Ghouls to a rapid truce at the same time.',
        '2015-10-20',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/tokyo-ghoul-vol-3.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        111,
        'Tokyo Ghoul, Vol. 4',
        'Sui Ishida',
        'Dark Fantasy, Supernatural Thriller',
        'Kaneki meets Shu Tsukiyama, known as The Gourmet for his interesting and sadistic tastes. And Kaneki learns more about what happened to Rize and what it means to be a One-Eyed Ghoul.',
        '2015-12-15',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/tokyo-ghoul-vol-4.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        111,
        'Tokyo Ghoul, Vol. 5',
        'Sui Ishida',
        'Dark Fantasy, Supernatural Thriller',
        'Kaneki, Nishio and Touka struggle to work together to rescue their human friend Kimi while Ghoul Investigator deaths skyrocket in wards 9 through 12. It all leads to an increase in CCG agents and an increased risk for Ghouls. As reinforcements are called in on both sides, the stakes are suddenly higher than ever.',
        '2016-02-16',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/tokyo-ghoul-vol-5.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        111,
        'Tokyo Ghoul, Vol. 6',
        'Sui Ishida',
        'Dark Fantasy, Supernatural Thriller',
        'Things heat up in the 11th Ward as the CCG investigates the high rate of investigator deaths. Kaneki has an explosive run-in with Aogiri Tree, essentially a Ghoul Gang, run by a Ghoul known only as the One-Eyed King.',
        '2016-04-19',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/tokyo-ghoul-vol-6.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        111,
        'Tokyo Ghoul, Vol. 7',
        'Sui Ishida',
        'Dark Fantasy, Supernatural Thriller',
        'Kaneki is captured and then tortured by Yamori, one of Aogiri Tree organization''s most sadistic members. To survive the interrogation, Kaneki will have to finally surrender to the Ghoul inside him, but if he does, it will change him permanently and push him even further away from being human.',
        '2016-06-21',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/tokyo-ghoul-vol-7.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        111,
        'Tokyo Ghoul, Vol. 8',
        'Sui Ishida',
        'Dark Fantasy, Supernatural Thriller',
        'The newly awakened Kaneki unleashes his monstrous strength to protect his friend Touka and finds himself irrevocably changed. Kaneki sets out on his own, determined to find out the truth behind what’s happening to him—and what the Aogiri Tree organization actually is.',
        '2016-08-16',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/tokyo-ghoul-vol-8.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        111,
        'Tokyo Ghoul, Vol. 9',
        'Sui Ishida',
        'Dark Fantasy, Supernatural Thriller',
        'Six months after their Aogiri Tree Operation, the CCG continues their investigation of the Gourmet and the Binge Eater. Kaneki and his colleagues search for Rize’s true identity brings them face-to-face with the mysterious Madame A.',
        '2016-10-18',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/tokyo-ghoul-vol-9.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        111,
        'Tokyo Ghoul, Vol. 10',
        'Sui Ishida',
        'Dark Fantasy, Supernatural Thriller',
        'While Kaneki and his friends tangle with the ghouls from the Aogiri Tree organization, the Commission of Counter Ghoul’s ongoing investigations bring them dangerously close to discovering Kaneki’s secret.',
        '2016-12-20',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/tokyo-ghoul-vol-10.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        111,
        'Tokyo Ghoul, Vol. 11',
        'Sui Ishida',
        'Dark Fantasy, Supernatural Thriller',
        'Amid clashes between Ghouls and the Commission of Counter Ghoul investigators at Doctor Kano’s underground facility, Kaneki finds himself locked in battle with Special Class Ghoul investigator Yukinori Shinohara. When the battle subsides, the CCG discovers shocking evidence that leads them closer to discovering the truth behind Kano’s sinister plans.',
        '2017-02-21',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/tokyo-ghoul-vol-11.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        111,
        'Tokyo Ghoul, Vol. 12',
        'Sui Ishida',
        'Dark Fantasy, Supernatural Thriller',
        'The 4th Ward falls under attack by Assistant Special Investigator Arima of the Commission of Counter Ghoul. Amon finds a connection between the CCG and an underground lab seemingly designed to research turning humans into Ghouls. And an old partnership re-forms that could spell trouble for the 20th Ward.',
        '2017-04-18',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/tokyo-ghoul-vol-12.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        111,
        'Tokyo Ghoul, Vol. 13',
        'Sui Ishida',
        'Dark Fantasy, Supernatural Thriller',
        'Investigators from the 20th Ward launch an initiative to take out the Ghoul known as the One-Eyed Owl, who has possible ties to both Akira and Yoshimura. An all-out assault on the Anteiku café, where the Owl is supposedly hiding, results in full-fledged battle.',
        '2017-06-20',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/tokyo-ghoul-vol-13.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        111,
        'Tokyo Ghoul, Vol. 14',
        'Sui Ishida',
        'Dark Fantasy, Supernatural Thriller',
        'As Kaneki and the fiercest fighter in the CCG, Arima, finally face off, several investigators launch an assault on Yoshimura, unaware of the danger that awaits them. The massive battle takes a turn for the worse when the One-Eyed Owl appears, leaving the fate of Kaneki and the CCG hanging in the balance.',
        '2017-08-15',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/tokyo-ghoul-vol-14.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        112,
        'Naruto, Vol. 1: Naruto Uzumaki',
        'Masashi Kishimoto',
        'Adventure, Fantasy Comedy, Martial Arts',
        'Twelve years ago the Village Hidden in the Leaves was attacked by a fearsome threat. A nine-tailed fox spirit claimed the life of the village leader, the Hokage, and many others. Today, the village is at peace and a troublemaking kid named Naruto is struggling to graduate from Ninja Academy. His goal may be to become the next Hokage, but his true destiny will be much more complicated. The adventure begins now!',
        '2003-08-06',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/naruto-vol-1.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        112,
        'Naruto, Vol. 2: The Worst Client',
        'Masashi Kishimoto',
        'Adventure, Fantasy Comedy, Martial Arts',
        'Tired of menial tasks, Naruto, Sasuke and Sakura ask for a tougher assignment. But you should always be careful what you wish for! Along with their teacher, Kakashi, the trio must now guard a cranky old man from the Land of the Waves. But Tazuna the bridgebuilder is in more danger than anyone could have imagined. And now the young ninja are too!',
        '2003-12-17',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/naruto-vol-2.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        112,
        'Naruto, Vol. 3: For the Sake of Dreams…!!',
        'Masashi Kishimoto',
        'Adventure, Fantasy Comedy, Martial Arts',
        'Naruto’s sensei Kakashi believes that the diablolical Zabuza survived their last battle. Now, in anticipation of their enemy’s return, Kakashi puts Naruto, Sasuke and Sakura through rigorous training programs to increase their focus and control. This time, the job of protecting the old bridge builder Tazuna and his family will be a hundred times more difficult!',
        '2004-04-14',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/naruto-vol-3.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        112,
        'Naruto, Vol. 4: The Hero''s Bridge!!',
        'Masashi Kishimoto',
        'Adventure, Fantasy Comedy, Martial Arts',
        'In the Land of Waves, Naruto and his teammates Sakura and Sasuke, along with their sensei Kakashi, struggle to protect the bridge builder Tazuna and his family from Gato’s hired thugs. When one of Naruto’s friends falls in battle, Naruto is faced with the most difficult choice of his life. How far will he go to protect his friends? And does he have what it takes to be a hero?',
        '2004-08-03',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/naruto-vol-4.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        112,
        'Naruto, Vol. 5: The Challengers!!',
        'Masashi Kishimoto',
        'Adventure, Fantasy Comedy, Martial Arts',
        'They’ve danced along the brink of death during training, but Naruto and friends now face their most terrifying challenge: exams! The ninja-in-training have signed up for the Chûnin Exams, which they must pass to advance to the rank of full-fledged shinobi. Passing or failing as a group, they’re only as strong as their weakest link…Naruto!',
        '2004-12-07',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/naruto-vol-5.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        112,
        'Naruto, Vol. 6: Sakura''s Decision!!',
        'Masashi Kishimoto',
        'Adventure, Fantasy Comedy, Martial Arts',
        'Naruto, Sasuke and Sakura passed the written portion of the Chûnin Exam, but that was only the beginning! Now in the thick of the exam’s second phase, held in the aptly named Forest of Death, instructor Mitarashi Anko has promised to cut the number of advancing teams by half. And a mysterious predator in their midst is after Sasuke!',
        '2005-04-05',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/naruto-vol-6.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        112,
        'Naruto, Vol. 7: The Path That Should Be Followed…!!',
        'Masashi Kishimoto',
        'Adventure, Fantasy Comedy, Martial Arts',
        'Deep within the Forest of Death, Naruto, Sasuke and Sakura are still reeling from Orochimaru’s attack…and now they must battle his minions, the mysterious Sound Ninja. And as Sasuke struggles with the strange force growing inside him, spreading like an infection from the curse-mark Orochimaru burned into his neck, time is running out for the student ninja to collect the scrolls they need to pass the Chûnin Exams!',
        '2005-08-02',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/naruto-vol-7.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        112,
        'Naruto, Vol. 8: Life and Death Battles!!',
        'Masashi Kishimoto',
        'Adventure, Fantasy Comedy, Martial Arts',
        'As the preliminaries to the third phase of the Journeyman Ninja Selection Exams begin, the student ninja face off against each other in no-holds-barred, one-on-one bouts. Deaf to Sakura’s pleas to withdraw from the contest and despite the crippling effects of the curse placed on him by the nefarious Orochimaru, Sasuke enters the first match against one of the vicious Sound Ninja spies. But with his signature fighting techniques suddenly off-limits, how can Sasuke possibly prevail? And even if he manages to survive the violent brawl, Orochimaru’s curse is threatening to change Sasuke forever!',
        '2005-12-06',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/naruto-vol-8.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        112,
        'Naruto, Vol. 9: Neji and Hinata',
        'Masashi Kishimoto',
        'Adventure, Fantasy Comedy, Martial Arts',
        'The student ninja unleash their signature moves as the preliminaries to the third phase of the Chûnin Exams continue. The heated, one-on-one battles bring out the best and the worst in the young ninja fighting to move on to the finals. When Hyuga clan members Neji and Hinata are pitted against each other, will old family grudges make their duel more vicious than the rest?',
        '2006-03-07',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/naruto-vol-9.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        112,
        'Naruto, Vol. 10: A Splendid Ninja…!!',
        'Masashi Kishimoto',
        'Adventure, Fantasy Comedy, Martial Arts',
        'With only a few matches left to be fought in the preliminaries to the third portion of the Journeyman Ninja Selection Exams, the highly anticipated bout between mysterious Sand ninja Gaara and intense, earnest Konoha ninja Rock Lee begins. Will Gaara’s bloodlust and his strange powers of sand manipulation be too much for Lee to handle? Or could Lee prove that dedication and an amazing work ethic are enough to make him a splendid ninja?',
        '2006-06-06',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/naruto-vol-10.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        112,
        'Naruto, Vol. 11: Desiring Apprenticeship?!',
        'Masashi Kishimoto',
        'Adventure, Fantasy Comedy, Martial Arts',
        'Now preparing for the finals of the Chûnin Selection Exams, Naruto studies with naughty new mentor Jiraiya and struggles to harness the power of the Nine-Tailed Fox chakra locked within him. Meanwhile, other ninja villages are forming secret alliances against Konohagakure…',
        '2006-09-05',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/naruto-vol-11.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        112,
        'Naruto, Vol. 12: The Great Flight!!',
        'Masashi Kishimoto',
        'Adventure, Fantasy Comedy, Martial Arts',
        'At last, the finals of the third phase of the Chûnin Selection Exams begin! In the first battle, Naruto faces off against Neji, widely considered to be the most talented young ninja in Konohagakure. With his newfound ability to access the power of the Nine-Tailed Fox, can Naruto beat his genius opponent? Or will Neji overcome his family''s troubled history to triumph in the match?',
        '2006-12-05',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/naruto-vol-12.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        112,
        'Naruto, Vol. 13: The Chūnin Exams, Concluded…!!',
        'Masashi Kishimoto',
        'Adventure, Fantasy Comedy, Martial Arts',
        'The final battle of the Chûnin Exam is at hand! Sasuke makes it to the arena in time to compete, but the anticipation has only whetted Gaara’s terrible bloodlust and strained his already fragile sanity. Can Gaara pull himself together in time to face Sasuke’s new-found strength? Or will the demon inside him take complete control and wreak havoc on Konohagakure?!',
        '2007-03-06',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/naruto-vol-13.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        112,
        'Naruto, Vol. 14: Hokage vs. Hokage!!',
        'Masashi Kishimoto',
        'Adventure, Fantasy Comedy, Martial Arts',
        'Their village is under attack, and Naruto, Sakura and Shikamaru can’t stay behind to defend it. They have a top priority mission to track down Sasuke and the Sand genin. But with nine bloodthirsty ninja on their heels, the hunters have quickly become the hunted! Back at the village, the Third Hokage is still trapped in Orochimaru’s impenetrable barrier. Pushed to the breaking point, the Hokage must decide how far he will go to save what is precious to him!',
        '2007-05-01',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/naruto-vol-14.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        112,
        'Naruto, Vol. 15: The Naruto Shinobi Handbook!!',
        'Masashi Kishimoto',
        'Adventure, Fantasy Comedy, Martial Arts',
        'The tension between Naruto and Gaara builds, and Naruto finds himself not only understanding his rival but also sympathizing with him. But that doesn’t mean he’s gone soft. As Gaara continues to mutate, Naruto prepares for the fight of his life!',
        '2007-07-03',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/naruto-vol-15.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        112,
        'Naruto, Vol. 16: Konoha Crush, Ended!!',
        'Masashi Kishimoto',
        'Adventure, Fantasy Comedy, Martial Arts',
        'Death in the village! When the dust settles from Orochimaru’s attack, the shinobi find that not everyone has survived. While the ninja mourn, an unlikely candidate is chosen for greatness, a long-lost ninja returns with a dangerous entourage, and Naruto finds his life in more turmoil than ever before.',
        '2007-09-04',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/naruto-vol-16.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        112,
        'Naruto, Vol. 17: Itachi''s Power!!',
        'Masashi Kishimoto',
        'Adventure, Fantasy Comedy, Martial Arts',
        'What does Sasuke’s older brother want with Naruto? As Jiraiya trains Naruto to push beyond his limits, secrets of the past are revealed, and a mysterious shinobi who could change everything begins to take center stage.',
        '2007-09-04',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/naruto-vol-17.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        112,
        'Naruto, Vol. 18: Tsunade''s Decision!!',
        'Masashi Kishimoto',
        'Adventure, Fantasy Comedy, Martial Arts',
        'Naruto’s training with Jiraiya intensifies, while Orochimaru uses threats to coerce a legendary kunoichi into helping him. But will her tragic past play a part in destroying Naruto’s future?',
        '2007-09-04',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/naruto-vol-18.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        112,
        'Naruto, Vol. 19: The Successor',
        'Masashi Kishimoto',
        'Adventure, Fantasy Comedy, Martial Arts',
        'It’s all-out shinobi war as Naruto, Tsunade, Jiraiya and Shizune take on Orochimaru and Kabuto in battle…with the final fate of Tsunade hanging on the outcome! Will her darkest fears finally become reality?!',
        '2007-10-02',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/naruto-vol-19.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        112,
        'Naruto, Vol. 20: Naruto vs. Sasuke!!',
        'Masashi Kishimoto',
        'Adventure, Fantasy Comedy, Martial Arts',
        'It’s ninja vs. ninja! And Sakura is caught in the middle! With the Sound Four looming close and Lee in the hospital, all three friends hurl toward an uncertain future and find that growing up sometimes means growing apart.',
        '2007-10-02',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/naruto-vol-20.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        112,
        'Naruto, Vol. 21: Unforgivable!!',
        'Masashi Kishimoto',
        'Adventure, Fantasy Comedy, Martial Arts',
        'Tsunade sends a team to hunt down the conflicted Sasuke, who’s made a terrible choice of new teammates. Are Naruto, Neji and the others capable of beating the Sound Four? They have no choice but to find out!',
        '2007-10-02',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/naruto-vol-21.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        112,
        'Naruto, Vol. 22: Reincarnation…!!',
        'Masashi Kishimoto',
        'Adventure, Fantasy Comedy, Martial Arts',
        'When Naruto and Shikamaru take off to save Sasuke from becoming part of Orochimaru’s ultimate master plan, Neji is left to fend for himself against the sinister Kidomaru! But Sasuke is still trapped in the Darkness. Will Naruto find him in time?',
        '2007-11-06',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/naruto-vol-22.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        112,
        'Naruto, Vol. 23: Trouble…!!',
        'Masashi Kishimoto',
        'Adventure, Fantasy Comedy, Martial Arts',
        'Orochimaru’s nefarious plans for Sasuke are revealed, and Naruto vows to save his friend. But first he must battle the mysterious Kimimaro, who has deadly past ties to the Sound Ninja Four!',
        '2007-11-06',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/naruto-vol-23.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        112,
        'Naruto, Vol. 24: Crisis, Crisis, Crisis!!',
        'Masashi Kishimoto',
        'Adventure, Fantasy Comedy, Martial Arts',
        'Kankuro, Temari and Gaara unexpectedly aid Konohagakure against the Sound Ninja. Could they have another purpose besides rekindling the old alliance between Leaf and Sand?',
        '2007-11-06',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/naruto-vol-24.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        112,
        'Naruto, Vol. 25: Itachi and Sasuke, Brothers',
        'Masashi Kishimoto',
        'Adventure, Fantasy Comedy, Martial Arts',
        'Sasuke delves deep to remember how his brother Itachi became the feared ninja he is today! In the bloody battle that ensues between Naruto and his best friend, Naruto realizes that being close to an Uchiha brother could mean his downfall.',
        '2007-12-04',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/naruto-vol-25.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        112,
        'Naruto, Vol. 26: The Day of Parting…!!',
        'Masashi Kishimoto',
        'Adventure, Fantasy Comedy, Martial Arts',
        'The battle between former best friends Sasuke and Naruto grows even more fierce. Will Sasuke risk everything, even Naruto’s life, to obtain the power of the Mangekyo?',
        '2007-12-04',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/naruto-vol-26.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        112,
        'Naruto, Vol. 27: The Day of Departure!!',
        'Masashi Kishimoto',
        'Adventure, Fantasy Comedy, Martial Arts',
        'Sakura, Sasuke and Naruto part ways to begin training with separate sensei. Plus, take a trip back in time to finally learn the true story of Kakashi’s greatest secret!',
        '2007-12-04',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/naruto-vol-27.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        112,
        'Naruto, Vol. 28: Naruto''s Homecoming!!',
        'Masashi Kishimoto',
        'Adventure, Fantasy Comedy, Martial Arts',
        'It’s been two years since Naruto left to train with Jiraiya. Now he reunites with his old friends to find out he’s still not the most accomplished of his former teammates. But when one of them is kidnapped, it’s up to Naruto to prove he’s got the stuff to save them!',
        '2008-03-04',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/naruto-vol-28.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        112,
        'Naruto, Vol. 29: Kakashi vs. Itachi!!',
        'Masashi Kishimoto',
        'Adventure, Fantasy Comedy, Martial Arts',
        'Naruto''s teacher and Sasuke''s brother finally face each other down. Plus, Gaara and Naruto discover more about their common enemy...the Akatsuki!',
        '2008-05-06',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/naruto-vol-29.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        112,
        'Naruto, Vol. 30: Granny Chiyo and Sakuraw',
        'Masashi Kishimoto',
        'Adventure, Fantasy Comedy, Martial Arts',
        'Sakura takes her place at the front of the fight to save Naruto. With Granny Chiyo at her side, she must battle Sasori, who can create golems from the undead. But Granny Chiyo is a puppet master too--only it could be Sakura''s strings she''s pulling!',
        '2008-07-01',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/naruto-vol-30.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        112,
        'Naruto, Vol. 31: Entrusted Feelings!!',
        'Masashi Kishimoto',
        'Adventure, Fantasy Comedy, Martial Arts',
        'Naruto and his fellow ninja engage in deadly conflict with the enemy. If any of them makes the wrong decision, it could be one of Naruto''s closest friends who pays the ultimate price.',
        '2008-09-02',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/naruto-vol-31.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        112,
        'Naruto, Vol. 32: The Road to Sasuke!!',
        'Masashi Kishimoto',
        'Adventure, Fantasy Comedy, Martial Arts',
        'A new ninja causes trouble among the ranks of Team Kakashi when they return from the battle against Sasori. The secrets this stranger hides could be disastrous for Naruto. Meanwhile, Naruto''s nemesis Orochimaru has troubles of his own--his stronghold may be infiltrated by a spy!',
        '2008-11-04',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/naruto-vol-32.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        112,
        'Naruto, Vol. 33: The Top-Secret Mission…!!',
        'Masashi Kishimoto',
        'Adventure, Fantasy Comedy, Martial Arts',
        'Morphing out of control, a stronger-than-ever Naruto turns on his own teammates! Orochimaru triggers a frightening change in Naruto as he reveals a sinister plot that''s been the death of far more people than anyone knew.',
        '2008-12-23',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/naruto-vol-33.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        112,
        'Naruto, Vol. 34: The Time of Reunion…!!',
        'Masashi Kishimoto',
        'Adventure, Fantasy Comedy, Martial Arts',
        'Naruto finally finds Sasuke! But Sasuke won''t return to Konoha without a fight. This time it might take all of Team Kakashi to bring him down--and bring him back.',
        '2009-02-03',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/naruto-vol-34.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        112,
        'Naruto, Vol. 35: The New Twosome!!',
        'Masashi Kishimoto',
        'Adventure, Fantasy Comedy, Martial Arts',
        'Naruto accelerates his training while the Akatsuki systematically continue their assault on those with the Tailed Beasts inside them. First on the list is Yukito, a ninja from the Land of Clouds believed to harbor the Two-Tailed Beast. Will yet another ninja fall to the evils of the Akatsuki?',
        '2009-02-03',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/naruto-vol-35.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        112,
        'Naruto, Vol. 36: Team 10',
        'Masashi Kishimoto',
        'Adventure, Fantasy Comedy, Martial Arts',
        'Asuma''s new team and the former Cell Number 10 battle Hidan of the Akatsuki, who may be the most unstoppable foe the Konoha ninja have encountered--and who could mean the end for one of Naruto''s longest-standing allies. As Naruto prepares for the worst, the Akatsuki reveals its master plan!',
        '2009-02-03',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/naruto-vol-36.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        112,
        'Naruto, Vol. 37: Shikamaru''s Battle!!',
        'Masashi Kishimoto',
        'Adventure, Fantasy Comedy, Martial Arts',
        'Shikamaru''s team is out for revenge against their mentor''s murderers. Tsunade tries to stop them, but Kakashi wants to help! As the divide among the ninja grows, the mysterious Akatsuki organization continues their brutal attack on the tailed spirits, the Biju, and the young ninja who host them, including Naruto! He''s older and stronger, but has Naruto trained enough?!',
        '2009-02-03',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/naruto-vol-37.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        112,
        'Naruto, Vol. 38: The Fruits of the Training…!!',
        'Masashi Kishimoto',
        'Adventure, Fantasy Comedy, Martial Arts',
        'Naruto finds that his new jutsu is harder to handle than he thought. Meanwhile, Sasuke seems to be falling even more under Orochimaru''s spell. Despite all Naruto''s efforts, he may have finally lost his best friend forever. But he''ll use all his skills as a ninja to keep that from happening!',
        '2009-03-03',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/naruto-vol-38.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        112,
        'Naruto, Vol. 39: The People Starting to Move',
        'Masashi Kishimoto',
        'Adventure, Fantasy Comedy, Martial Arts',
        'It''s shades of the influence of Orochimaru when Sasuke names his new ninja cell The Hebi. While Naruto and the others try to keep tabs on Sasuke, their long-lost pal ends up in fierce battle with an old enemy. The outcome could bring the ninja world as Naruto knows it to an end faster than he ever imagined!',
        '2009-03-03',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/naruto-vol-39.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        112,
        'Naruto, Vol. 40: The Ultimate Art!!',
        'Masashi Kishimoto',
        'Adventure, Fantasy Comedy, Martial Arts',
        'It''s Deidara vs. Sasuke! Is even Deidara''s Ultimate Art no match for the all-powerful new Sasuke? Plus, deep inside the Land of Rain lies a secret of the Akatsuki that sheds doubt on the mysterious organization''s true intentions as well as their bizarre leader, Pain.',
        '2009-03-03',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/naruto-vol-40.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        112,
        'Naruto, Vol. 41: Jiraiya''s Choice!!',
        'Masashi Kishimoto',
        'Adventure, Fantasy Comedy, Martial Arts',
        'A mystery from Jiraiya''s youth! What did Naruto''s teacher do in his past that could have deadly consequences today? Find out as Jiraiya''s investigation into the secrets of Pain and the Akatsuki reveals shocking news!',
        '2009-03-03',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/naruto-vol-41.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        112,
        'Naruto, Vol. 42: The Secret of the Mangekyō…!!',
        'Masashi Kishimoto',
        'Adventure, Fantasy Comedy, Martial Arts',
        'To truly end the Akatsuki''s reign of pain, Naruto''s teacher Jiraiya must delve deep into the past to uncover the secret of Pain''s origin. At the same time, Sasuke moves toward the final battle of the Uchiha brothers when he closes in on the elusive Itachi!',
        '2009-04-07',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/naruto-vol-42.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        112,
        'Naruto, Vol. 43: The One Who Knows the Truth',
        'Masashi Kishimoto',
        'Adventure, Fantasy Comedy, Martial Arts',
        'The time has come for the secrets of the Uchiha to be told. What Sasuke finally finds out about his family''s damaged past will rock Naruto''s former teammate to the core of his existence. Prepare for the ultimate reveal. It''s time to change the world of Naruto forever!',
        '2009-04-07',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/naruto-vol-43.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        112,
        'Naruto, Vol. 44: Handing Down Senjutsu…!!',
        'Masashi Kishimoto',
        'Adventure, Fantasy Comedy, Martial Arts',
        'Naruto must decipher the cryptic last words of his beloved mentor. What did Jiraiya find out about the leader of the Akatsuki that was so important he had to hide it in code? And can Naruto stand a fighting chance against those who managed to take down one of the Three Great Shinobi?',
        '2009-04-07',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/naruto-vol-44.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        112,
        'Naruto, Vol. 45: The Battlefield, Konoha!!',
        'Masashi Kishimoto',
        'Adventure, Fantasy Comedy, Martial Arts',
        'Sasuke and Naruto find that their powers are ever-increasing. Sasuke can now use the Mangekyo Sharingan in multiple ways, and Naruto may have become even more powerful than his fallen sensei, Jiraiya! But is anyone powerful enough to stop the ultimate attack as the Pains of the Akatsuki launch their deadly strike against Naruto''s home village?!',
        '2009-07-07',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/naruto-vol-45.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        112,
        'Naruto, Vol. 46: Naruto Returns!!',
        'Masashi Kishimoto',
        'Adventure, Fantasy Comedy, Martial Arts',
        'Naruto''s friends are tested as an attempt to overthrow Tsunade begins and they must all fight--or fall. New secrets about Pain are revealed, but they only add to the mystery of his identity. As Pain commences with the final destruction of Konoha, Naruto and the Toads prepare to take him on in battle. Can Naruto save his beloved village?',
        '2009-10-06',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/naruto-vol-46.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        112,
        'Naruto, Vol. 47: The Seal Destroyed!!',
        'Masashi Kishimoto',
        'Adventure, Fantasy Comedy, Martial Arts',
        'Naruto inches ever closer to discovering the true identity of his nemesis, Pain. But is it worth it as the frustrated ninja begins to morph at last into the dreaded Nine Tails? Plus an unexpected confession reveals incredible secrets about his past as Naruto prepares for the ultimate battle with Pain. Can the chakra-challenged Naruto win when one misstep could spell disaster?',
        '2010-02-02',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/naruto-vol-47.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        112,
        'Naruto, Vol. 48: The Joyous Village!!',
        'Masashi Kishimoto',
        'Adventure, Fantasy Comedy, Martial Arts',
        'Finally face-to-face with his ultimate nemesis, Naruto finds out there''s way more to the true Pain than he could have ever imagined. As the consequences of the tumultuous politics of the past come to light, an unexpected turn of events puts a new ninja in power in Konoha. And the first act by the new leader will change Naruto''s world forever.',
        '2010-06-01',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/naruto-vol-48.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        112,
        'Naruto, Vol. 49: The Five Kage Summit, Commences…!!',
        'Masashi Kishimoto',
        'Adventure, Fantasy Comedy, Martial Arts',
        'As the five leaders of the strongest villages in the ninja world meet to discuss the fate of their universe--and how to deal with the ever-looming threat of the rogue organization, the Akatsuki--plans are made that will affect Naruto deeply. The new Hokage, leader of Naruto''s village, is not afraid to make the final end move against Naruto''s old pal, Sasuke!',
        '2010-10-05',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/naruto-vol-49.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        112,
        'Naruto, Vol. 50: Battle of the Death inside the Water Prison!!',
        'Masashi Kishimoto',
        'Adventure, Fantasy Comedy, Martial Arts',
        'Killer Bee vs. Kisame! Plus, the realization of Naruto''s worst nightmare seems inevitable as the war he''s tried to stop for so long looms on the horizon. And Sakura corners Naruto with a reveal that''s gonna knock him for a serious loop. Then, a truth behind the modern ninja world sheds new light on Naruto''s true role in the fate of his universe.',
        '2011-02-01',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/naruto-vol-50.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        112,
        'Naruto, Vol. 51: Sasuke vs. Danzō…!!',
        'Masashi Kishimoto',
        'Adventure, Fantasy Comedy, Martial Arts',
        'Sasuke finally takes on Danzo, the leader of Konoha, determined to interrogate him about the Uchiha clan and what really happened between the political factions of Konoha and his brother, Itachi.',
        '2011-06-07',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/naruto-vol-51.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        112,
        'Naruto, Vol. 52: Everyone of Team 7!!',
        'Masashi Kishimoto',
        'Adventure, Fantasy Comedy, Martial Arts',
        'Sasuke, Sakura and Naruto finally meet, as the former classmates'' complicated past gives way to a violent and unsure future. Naruto realizes he must eventually battle Sasuke one-on-one...to the death! But with Sasuke and his dark allies bent on complete destruction, and political intrigue in the villages, will the powerful Allied Shinobi Forces allow the two "friends" to meet in battle?!',
        '2011-09-06',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/naruto-vol-52.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        112,
        'Naruto, Vol. 53: Naruto''s Birth',
        'Masashi Kishimoto',
        'Adventure, Fantasy Comedy, Martial Arts',
        'Naruto faces his inner demons at the Waterfall of Truth! Can he tame the darkness inside himself while still retaining his biju''s power? An important figure from his past shows up during the struggle to relate the history of his family and village, revealing astonishing new information about Naruto and Nine Tails!',
        '2011-12-06',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/naruto-vol-53.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        112,
        'Naruto, Vol. 54: A Suspension Bridge to Peace',
        'Masashi Kishimoto',
        'Adventure, Fantasy Comedy, Martial Arts',
        'Naruto and his team engage in an intense battle with the Akatsuki organization as both sides seek the power to determine the future of their land. Internecine fighting weakens the Akatsuki, but will their dark forces sideline Naruto?!',
        '2012-01-03',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/naruto-vol-54.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        112,
        'Naruto, Vol. 55: The Great War Breaks Out!',
        'Masashi Kishimoto',
        'Adventure, Fantasy Comedy, Martial Arts',
        'Evil masterminds Kabuto and Madara instigate a skirmish with Naruto and friends on Turtle Island. The Allied Shinobi Forces prepare to attack, but are they ready for Kabuto''s horde of reanimated dead ninja?!',
        '2012-03-06',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/naruto-vol-55.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        112,
        'Naruto, Vol. 56: Reunited, Team Asuma!',
        'Masashi Kishimoto',
        'Adventure, Fantasy Comedy, Martial Arts',
        'Naruto and the Allied Shinobi Forces battle Kabuto’s hordes of reanimated ninja soldiers. In the process, they come face-to-face with old friends brought back from the dead…plus enemies and weapons more fearsome than any they could have imagined!',
        '2012-05-08',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/naruto-vol-56.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        112,
        'Naruto, Vol. 57: Naruto towards the Battlefield…!!',
        'Masashi Kishimoto',
        'Adventure, Fantasy Comedy, Martial Arts',
        'Madara of the Akatsuki joins the fray on the battlefield. His powerful attacks, and a secret plan, take their toll on the Allied Shinobi Forces. Naruto and Bee rush to help their friends, but the leader of the Cloud Village will do anything to stop Naruto from risking his life—even if he has to fight Naruto to do it!',
        '2012-07-10',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/naruto-vol-57.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        112,
        'Naruto, Vol. 58: Naruto vs. Itachi!!',
        'Masashi Kishimoto',
        'Adventure, Fantasy Comedy, Martial Arts',
        'Kabuto’s hold over his army of undead minions tightens as he senses that he’s losing power over the stronger members of his Immortal Corps, including Nagato Pain. Sasuke’s brother, Itachi, may have the best chance of breaking Kabuto’s hold. But he’s still not completely in control of his actions, which means Naruto may have to take him down once and for all.',
        '2012-09-11',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/naruto-vol-58.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        112,
        'Naruto, Vol. 59: The Five Kage Gathered…!!',
        'Masashi Kishimoto',
        'Adventure, Fantasy Comedy, Martial Arts',
        'As powerful as they are, Naruto and his friends, including all five village Kage, can’t seem to gain ground over Kabuto’s army of undead ninja. And now, the biggest surprise resurrection of all raises a question they all thought had already been answered: just who is Madara and what does he really want?!',
        '2012-11-06',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/naruto-vol-59.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        112,
        'Naruto, Vol. 60: Kurama!!',
        'Masashi Kishimoto',
        'Adventure, Fantasy Comedy, Martial Arts',
        'Now aligned with the tailed beasts and his fellow jinchûriki hosts more than ever, Naruto impresses the Allied Shinobi Forces with his newfound strength. But his comrades are not going to leave this final battle with the forces of Tobi up to Naruto alone. As they rush to assist their friend, Sasuke returns. And this time, he’s intent on taking out Naruto once and for all.',
        '2013-02-05',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/naruto-vol-60.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        112,
        'Naruto, Vol. 61: Brothers, Fight Together!!',
        'Masashi Kishimoto',
        'Adventure, Fantasy Comedy, Martial Arts',
        'As Madara uses his dominating power to fend off the Five Kage, Sasuke is reunited with his brother Itachi. Can the brothers put aside their differences and help each other out? When they come face to face with Kabuto, the man who revived Itachi from the dead, they’ll have to team up if they have any hope of survival!',
        '2013-05-07',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/naruto-vol-61.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        112,
        'Naruto, Vol. 62: Crack',
        'Masashi Kishimoto',
        'Adventure, Fantasy Comedy, Martial Arts',
        'With Itachi having stopped Kabuto, it’s time for the Edotensei warriors to finally be returned to the afterlife! This means that Itachi’s time on earth will also be coming to an end. How will Sasuke deal with losing his brother once again? And what dark tricks does Madara have up his sleeve?!',
        '2013-08-06',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/naruto-vol-62.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        112,
        'Naruto, Vol. 63: Dream World',
        'Masashi Kishimoto',
        'Adventure, Fantasy Comedy, Martial Arts',
        'With the help of Kakashi and Guy, Naruto seems to have found a way around Tobi''s invincible abilities. But why do Tobi''s techniques seem to mimic Kakashi''s so closely? And when Tobi''s mask is finally torn off, will the revelation shock the ninja world?!',
        '2013-11-05',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/naruto-vol-63.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        112,
        'Naruto, Vol. 64: Ten-Tails',
        'Masashi Kishimoto',
        'Adventure, Fantasy Comedy, Martial Arts',
        'With the masked man''s identity revealed as Obito, Kakashi''s resolve is severely shaken. It will be up to Naruto to inspire his old master to continue the fight. But when Ten Tails is finally awakened, will the entire ninja world be doomed?',
        '2014-01-07',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/naruto-vol-64.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        112,
        'Naruto, Vol. 65: Hashirama and Madara',
        'Masashi Kishimoto',
        'Adventure, Fantasy Comedy, Martial Arts',
        'As the battle against Obito and Madara continues to heat up, Sasuke has Orochimaru revive the previous four Hokage! In order to learn the truth, Sasuke will listen to First Hokage Hashirama''s tale of how the village was founded. But what will Sasuke''s next move be once he gets what he wants?!',
        '2014-04-01',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/naruto-vol-65.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        112,
        'Naruto, Vol. 66: A New Three-Way Deadlock',
        'Masashi Kishimoto',
        'Adventure, Fantasy Comedy, Martial Arts',
        'Naruto will have to summon all of his Nine Tails power if he hopes to stand up against the devastating team of Obito and Madara. Luckily for the Allied Shinobi Forces, the greatest help they could ever wish for is on the way. And when Naruto, Sasuke and Sakura are finally reunited, the whole direction of the war may change dramatically!',
        '2014-07-01',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/naruto-vol-66.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        112,
        'Naruto, Vol. 67: Breakthrough',
        'Masashi Kishimoto',
        'Adventure, Fantasy Comedy, Martial Arts',
        'Obito has shocked the ninja world by absorbing Ten Tails into himself and transforming into the ultimate jinchuriki. But what is the extent of Obito’s power, and can he even control it? Naruto and Sasuke will have to team up with the revived Hokage to even stand a chance!',
        '2014-10-07',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/naruto-vol-67.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        112,
        'Naruto, Vol. 68: Furrow',
        'Masashi Kishimoto',
        'Adventure, Fantasy Comedy, Martial Arts',
        'Even as the Shinobi Alliance’s resolve begins to falter in the face of Obito’s overwhelming power, Naruto refuses to give in. But how can he turn the tables with the odds so stacked against him? Can Naruto and Sasuke work together long enough to lead the ninja world to victory?!',
        '2014-12-02',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/naruto-vol-68.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        112,
        'Naruto, Vol. 69: The Beginning of the Crimson Spring',
        'Masashi Kishimoto',
        'Adventure, Fantasy Comedy, Martial Arts',
        'With Obito finally defeated, all attention now turns to the man behind everything bad that has happened, Madara. Naruto and Sasuke will need to work together if they have any chance of stopping this fearsome foe. But what will happen when the Nine Tails fox demon is forcibly removed from Naruto?!',
        '2015-03-03',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/naruto-vol-69.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        112,
        'Naruto, Vol. 70: Naruto and the Sage of Six Paths…!!',
        'Masashi Kishimoto',
        'Adventure, Fantasy Comedy, Martial Arts',
        'Even as the Shinobi Alliance’s resolve begins to falter in the face of Obito’s overwhelming power, Naruto refuses to give in. But how can he turn the tables with the odds so stacked against him? Can Naruto and Sasuke work together long enough to lead the ninja world to victory?!',
        '2015-06-02',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/naruto-vol-70.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        112,
        'Naruto, Vol. 71: I Love You',
        'Masashi Kishimoto',
        'Adventure, Fantasy Comedy, Martial Arts',
        'With the Infinite Tsukuyomi activated, the entire world is plunged into darkness. And to make matters worse, Black Zetsu has revived Kaguya, the very originator of chakra. Naruto and Sasuke have been given special powers by the Sage of Six Paths, but can they seal away Kaguya before she destroys everything?!',
        '2015-08-04',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/naruto-vol-71.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        112,
        'Naruto, Vol. 72: Naruto Uzumaki!!',
        'Masashi Kishimoto',
        'Adventure, Fantasy Comedy, Martial Arts',
        'With Naruto and Sasuke working together, Kaguya is finally sealed away for good. But just when it seems that the ninja world can find true peace, one more obstacle appears. Fueled by opposing ideals, Naruto and Sasuke will determine the future of the world in one final fight!',
        '2015-10-06',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/naruto-vol-72.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        113,
        'Vagabond, Vol. 1',
        'Takehiko Inoue',
        'Epic, Historical, Martial Arts',
        '',
        '2002-04-05',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/vagabond-vol-1.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        113,
        'Vagabond, Vol. 2',
        'Takehiko Inoue',
        'Epic, Historical, Martial Arts',
        '',
        '2002-07-06',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/vagabond-vol-2.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        113,
        'Vagabond, Vol. 3',
        'Takehiko Inoue',
        'Epic, Historical, Martial Arts',
        '',
        '2002-10-06',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/vagabond-vol-3.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        113,
        'Vagabond, Vol. 4',
        'Takehiko Inoue',
        'Epic, Historical, Martial Arts',
        '',
        '2003-01-01',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/vagabond-vol-4.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        113,
        'Vagabond, Vol. 5',
        'Takehiko Inoue',
        'Epic, Historical, Martial Arts',
        '',
        '2003-03-03',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/vagabond-vol-5.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        113,
        'Vagabond, Vol. 6',
        'Takehiko Inoue',
        'Epic, Historical, Martial Arts',
        '',
        '2003-07-07',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/vagabond-vol-6.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        113,
        'Vagabond, Vol. 7',
        'Takehiko Inoue',
        'Epic, Historical, Martial Arts',
        '',
        '2003-10-15',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/vagabond-vol-7.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        113,
        'Vagabond, Vol. 8',
        'Takehiko Inoue',
        'Epic, Historical, Martial Arts',
        '',
        '2003-12-31',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/vagabond-vol-8.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        113,
        'Vagabond, Vol. 9',
        'Takehiko Inoue',
        'Epic, Historical, Martial Arts',
        '',
        '2004-03-31',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/vagabond-vol-9.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        113,
        'Vagabond, Vol. 10',
        'Takehiko Inoue',
        'Epic, Historical, Martial Arts',
        '',
        '2004-05-05',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/vagabond-vol-10.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        113,
        'Vagabond, Vol. 11',
        'Takehiko Inoue',
        'Epic, Historical, Martial Arts',
        '',
        '2004-06-16',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/vagabond-vol-11.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        113,
        'Vagabond, Vol. 12',
        'Takehiko Inoue',
        'Epic, Historical, Martial Arts',
        '',
        '2004-07-07',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/vagabond-vol-12.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        113,
        'Vagabond, Vol. 13',
        'Takehiko Inoue',
        'Epic, Historical, Martial Arts',
        '',
        '2004-08-10',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/vagabond-vol-13.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        113,
        'Vagabond, Vol. 14',
        'Takehiko Inoue',
        'Epic, Historical, Martial Arts',
        '',
        '2004-09-07',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/vagabond-vol-14.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        113,
        'Vagabond, Vol. 15',
        'Takehiko Inoue',
        'Epic, Historical, Martial Arts',
        '',
        '2004-10-12',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/vagabond-vol-15.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        113,
        'Vagabond, Vol. 16',
        'Takehiko Inoue',
        'Epic, Historical, Martial Arts',
        '',
        '2004-11-10',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/vagabond-vol-16.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        113,
        'Vagabond, Vol. 17',
        'Takehiko Inoue',
        'Epic, Historical, Martial Arts',
        '',
        '2004-12-14',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/vagabond-vol-17.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        113,
        'Vagabond, Vol. 18',
        'Takehiko Inoue',
        'Epic, Historical, Martial Arts',
        '',
        '2005-01-11',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/vagabond-vol-18.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        113,
        'Vagabond, Vol. 19',
        'Takehiko Inoue',
        'Epic, Historical, Martial Arts',
        '',
        '2005-02-15',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/vagabond-vol-19.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        113,
        'Vagabond, Vol. 20',
        'Takehiko Inoue',
        'Epic, Historical, Martial Arts',
        '',
        '2005-03-15',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/vagabond-vol-20.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        113,
        'Vagabond, Vol. 21',
        'Takehiko Inoue',
        'Epic, Historical, Martial Arts',
        '',
        '2006-06-20',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/vagabond-vol-21.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        113,
        'Vagabond, Vol. 22',
        'Takehiko Inoue',
        'Epic, Historical, Martial Arts',
        '',
        '2006-08-15',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/vagabond-vol-22.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        113,
        'Vagabond, Vol. 23',
        'Takehiko Inoue',
        'Epic, Historical, Martial Arts',
        '',
        '2006-10-17',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/vagabond-vol-23.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        113,
        'Vagabond, Vol. 24',
        'Takehiko Inoue',
        'Epic, Historical, Martial Arts',
        '',
        '2007-02-20',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/vagabond-vol-24.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        113,
        'Vagabond, Vol. 25',
        'Takehiko Inoue',
        'Epic, Historical, Martial Arts',
        '',
        '2007-05-15',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/vagabond-vol-25.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        113,
        'Vagabond, Vol. 26',
        'Takehiko Inoue',
        'Epic, Historical, Martial Arts',
        '',
        '2007-10-23',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/vagabond-vol-26.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        113,
        'Vagabond, Vol. 27',
        'Takehiko Inoue',
        'Epic, Historical, Martial Arts',
        '',
        '2008-03-18',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/vagabond-vol-27.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        113,
        'Vagabond, Vol. 28',
        'Takehiko Inoue',
        'Epic, Historical, Martial Arts',
        '',
        '2008-10-21',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/vagabond-vol-28.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        113,
        'Vagabond, Vol. 29',
        'Takehiko Inoue',
        'Epic, Historical, Martial Arts',
        '',
        '2009-03-19',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/vagabond-vol-29.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        113,
        'Vagabond, Vol. 30',
        'Takehiko Inoue',
        'Epic, Historical, Martial Arts',
        '',
        '2009-11-17',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/vagabond-vol-30.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        113,
        'Vagabond, Vol. 31',
        'Takehiko Inoue',
        'Epic, Historical, Martial Arts',
        '',
        '2010-01-19',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/vagabond-vol-31.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        113,
        'Vagabond, Vol. 32',
        'Takehiko Inoue',
        'Epic, Historical, Martial Arts',
        '',
        '2010-08-17',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/vagabond-vol-32.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        113,
        'Vagabond, Vol. 33',
        'Takehiko Inoue',
        'Epic, Historical, Martial Arts',
        '',
        '2010-10-19',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/vagabond-vol-33.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        113,
        'Vagabond, Vol. 34',
        'Takehiko Inoue',
        'Epic, Historical, Martial Arts',
        '',
        '2013-03-19',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/vagabond-vol-34.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        113,
        'Vagabond, Vol. 35',
        'Takehiko Inoue',
        'Epic, Historical, Martial Arts',
        '',
        '2014-03-18',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/vagabond-vol-35.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        113,
        'Vagabond, Vol. 36',
        'Takehiko Inoue',
        'Epic, Historical, Martial Arts',
        '',
        '2010-10-21',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/vagabond-vol-36.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        113,
        'Vagabond, Vol. 37',
        'Takehiko Inoue',
        'Epic, Historical, Martial Arts',
        '',
        '2015-04-21',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/vagabond-vol-37.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        114,
        'Vinland Saga 1',
        'Makoto Yukimura',
        'Adventure, Epic, Historical',
        'As a child, Thorfinn sat at the feet of the great Leif Ericson and thrilled to wild tales of a land far to the west. But his youthful fantasies were shattered by a mercenary raid. Raised by the Vikings who murdered his family, Thorfinn became a terrifying warrior, forever seeking to kill the band''s leader, Askeladd, and avenge his father. Sustaining Throfinn through his ordeal are his pride in his family and his dreams of a fertile westward land, a land without war or slavery...the land Leif called Vinland.',
        '2006-08-23',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/vinland-saga-vol-1.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        114,
        'Vinland Saga 2',
        'Makoto Yukimura',
        'Adventure, Epic, Historical',
        'The foolish King Ethelred has fled, and Askeladd''s band is one of hundreds plundering the English countryside. Yet victory brings no peace to the elderly Danish King Sweyn, who worries that his untested, sensitive son Canute will never be ready to take the throne. The king''s attempt to force his son to become a man places the young prince within the grasp of the gleeful killer Thorkell! Whoever holds Canute holds the key to the thrones of England and Denmark – and Askeladd has his own reasons for joining the fray!',
        '2006-09-22',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/vinland-saga-vol-2.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        114,
        'Vinland Saga 3',
        'Makoto Yukimura',
        'Adventure, Epic, Historical',
        'In a gambit to become the power behind the Danish and English thrones, Askeladd has taken the prince, Canute, and plunged deep into a winter storm behind enemy lines. Canute''s father, King Sweyn, gives him up for dead in his haste to suppress English resistance. But Askeladd''s small band can''t outrun the tenacious maniac Thorkell forever, and when the warriors finally clash, a storm of sweat and gore ensues that will turn a boy into a man and a hostage into a ruler of men!',
        '2006-10-23',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/vinland-saga-vol-3.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        114,
        'Vinland Saga 4',
        'Makoto Yukimura',
        'Adventure, Epic, Historical',
        'Pushed to the brink of despair after his father attempted to have him killed, Prince Canute has experienced an awakening, transforming him from a timid, gentle boy into a clear-eyed man with the heart of a king. But a king needs a crown, and Canute now knows that nothing will be given to him. If he wants to rule, he will have to prove his ruthlessness with a plot that will change the fate of the kingdom and spatter the throne with blood! Meanwhile, Thorfinn watches events unfold that could steal away the vengeance he has waited so long to achieve…',
        '2007-02-23',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/vinland-saga-vol-4.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        114,
        'Vinland Saga 5',
        'Makoto Yukimura',
        'Adventure, Epic, Historical',
        'After the assassination of King Sweyn and the execution of Askeladd, Thorfinn lost the object of his vengeance, his sense of purpose, and his freedom. Now a broken young man, he labors far from the battlefield, clearing a forest for his slave master’s farm alongside the amiable Einar. But a sudden and brutal tragedy will shock Thorfinn out of his apathy, and force him to answer the question, “Do I still want to live?”',
        '2007-10-23',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/vinland-saga-vol-5.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        114,
        'Vinland Saga 6',
        'Makoto Yukimura',
        'Adventure, Epic, Historical',
        'As Canute plots to become ruler of the entire Danish world, Thorfinn’s only ambition is to see a harvest profitable enough to buy his own life back. But the fates of prince and slave will come together once again, as Canute plans to seize Ketil Farm from its kindhearted master. What sinister tricks does the have up his sleeve, and could they dash Thorfinn’s hopes for freedom? Meanwhile, Einar’s infatuation with Arnheid takes an unexpected turn when her former husband – an escaped slave – barges onto the farm, insisting she run away with him…',
        '2008-06-23',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/vinland-saga-vol-6.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        114,
        'Vinland Saga 7',
        'Makoto Yukimura',
        'Adventure, Epic, Historical',
        'His army starving for resources, King Canute schemes to confiscate Ketil''s farm. Ketil and his sons become fugitives, barely escaping the capital aboard Leif Ericson''s ship, but Canute follows in pursuit with his best men. Upon Ketil’s return, he finds his beloved slave Arnheid has helped her former husband, a runaway who has killed many of Ketil’s bodyguards, escape. Beset by betrayal on all sides, there may be no way out for Ketil, but Thorfinn finally has his freedom. Yet, the son of Thors feels bound to Denmark by his unfinished business with Canute…',
        '2009-02-23',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/vinland-saga-vol-7.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        114,
        'Vinland Saga 8',
        'Makoto Yukimura',
        'Adventure, Epic, Historical',
        'At the turn of the 11th century, the North Sea is in the grip of the Viking terror. The clever Askeladd leads his small band of mercenaries into London, with the aid of the ruthless young Thorfinn, son of a warrior in the dreaded Jomsvikings. But this is an alliance of convenience: Thorfinn has sworn to kill Askeladd one day to avenge his father''s death. When a race begins to capture the prince and secure the rights to the throne, personal grudges will clash with the fate of a kingdom, and blood will be spilled!',
        '2009-09-23',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/vinland-saga-vol-8.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        114,
        'Vinland Saga 9',
        'Makoto Yukimura',
        'Adventure, Epic, Historical',
        'Thorfinn and his crew are on their way to Greece, the first leg of their expedition to Vinland. Having landed near Bergen, in Norway, Thorfinn is attacked by a bear, only to be saved by a fierce huntress named Hild. While sharing a meal together, Hild recounts how her village and family were massacred many years ago—a story Thorfinn knows quite intimately. Now, Thorfinn must face Hild and his own violent past in order to press forward. As his journey progresses, Thorfinn encounters more factions that do not share his vision, and a war in the name of Vinland may be looming on the horizon.',
        '2010-06-23',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/vinland-saga-vol-9.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        114,
        'Vinland Saga 10',
        'Makoto Yukimura',
        'Adventure, Epic, Historical',
        'After months of hard labor as a farm slave, Thorfinn begins to realize what his father meant by the words, "A true warrior needs no sword." Perhaps he can find a new purchase on life in the mysterious land he heard tell of in his childhood: the continent to the west known as Vinland.',
        '2011-04-22',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/vinland-saga-vol-10.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        114,
        'Vinland Saga 11',
        'Makoto Yukimura',
        'Adventure, Epic, Historical',
        'Thanks to his claim by lineage, the attackers surrounding Jomsborg want Thorfinn to be their leader, but it is a mantle he intensely rejects. When the battle for leadership over the powerful Jomsvikings reaches a stalemate, Thorfinn must make a critical decision. With Gudrid held captive within the fortressed city, walking away will not be an option. He must infiltrate Jomsborg to break her out, and the ensuing battle will leave the greatest mercenary force in the North Sea changed forever...',
        '2012-01-23',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/vinland-saga-vol-11.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        114,
        'Vinland Saga 12',
        'Makoto Yukimura',
        'Adventure, Epic, Historical',
        'Sigurd returns home to Iceland to face the horrible Halfdan, but a father and a king can only be as good as his word—a blessing he refuses to bestow to Sigurd without a ﬁght. All the while, Gudrid joins Thorﬁnn and the crew on their journey to Thorﬁnn’s childhood home, where Halfdan’s presence looms mightily… However, with some help from fresh faces and promising volunteers, the day the ships set oﬀ for Vinland is imminent.',
        '2012-11-22',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/vinland-saga-vol-12.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        114,
        'Vinland Saga 13',
        'Makoto Yukimura',
        'Adventure, Epic, Historical',
        'Thorfinn''s travels have taken him from Iceland to England, Denmark, the distant trading posts of the Byzantine Empire, and back home again. On the journey, he has amassed scars, losses, and sins to atone for, but also found strength in his friends, in his new wife, and in the dream that he''s never let go, of a new land free of brutality and slavery. At last, the moment has come to set foot on Vinland--not the misty ideal he has carried there, but the real thing--and to meet the people who have made it their home for generations before Thorfinn''s quest began...',
        '2013-07-23',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/vinland-saga-vol-13.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        115,
        'Spy × Family, Vol. 1',
        'Tatsuya Endo',
        'Action, Spy Comedy',
        'Not one to depend on others, Twilight has his work cut out for him procuring both a wife and a child for his mission to infiltrate an elite private school. What he doesn’t know is that the wife he’s chosen is an assassin and the child he’s adopted is a telepath!',
        '2020-06-02',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/spy-x-family-vol-1.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        115,
        'Spy × Family, Vol. 2',
        'Tatsuya Endo',
        'Action, Spy Comedy',
        'Twilight must infiltrate the prestigious Eden Academy to get close to his target Donovan Desmond, but has he ruined his daughter Anya’s chances with his outburst during the admissions interview? Perhaps the truly impossible mission this time is making sure Anya both becomes an exemplary student and befriends Donovan’s arrogant son Damian!',
        '2020-09-01',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/spy-x-family-vol-2.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        115,
        'Spy × Family, Vol. 3',
        'Tatsuya Endo',
        'Action, Spy Comedy',
        'Twilight has overcome many challenges in putting together the Forger family, but now all his hard work might come undone when Yor’s younger brother Yuri pops in for a surprise visit! Can Twilight outsmart Yuri, who actually works for the Ostanian secret service?!',
        '2020-12-01',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/spy-x-family-vol-3.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        115,
        'Spy × Family, Vol. 4',
        'Tatsuya Endo',
        'Action, Spy Comedy',
        'The Forgers look into adding a dog to their family, but this is no easy task—especially when Twilight has to simultaneously foil an assassination plot against a foreign minister! The perpetrators plan to use trained dogs for the attack, but Twilight gets some unexpected help to stop these terrorists.',
        '2021-03-02',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/spy-x-family-vol-4.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        115,
        'Spy × Family, Vol. 5',
        'Tatsuya Endo',
        'Action, Spy Comedy',
        'Anya Forger has been trying her best to befriend Damian Desmond, the son of the powerful Ostanian political leader Donovan Desmond, but her attempts have been constantly rebuffed. Despite the setbacks, Anya is determined to gain access to the Desmonds’ inner circle and even devises a new plan—acing her midterm exams to earn stella stars! Can the academically challenged Anya pull off this feat for the sake of world peace?',
        '2021-06-08',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/spy-x-family-vol-5.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        115,
        'Spy × Family, Vol. 6',
        'Tatsuya Endo',
        'Action, Spy Comedy',
        'Twilight and Nightfall enter an underground tennis tournament, hoping for an opportunity to obtain an intelligence document that threatens to bring the world to the brink of war! But will their mission be compromised by Nightfall’s secret crush on Twilight?!',
        '2021-10-05',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/spy-x-family-vol-6.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        115,
        'Spy × Family, Vol. 7',
        'Tatsuya Endo',
        'Action, Spy Comedy',
        'As Donovan Desmond is about to share a rare family moment with his son Damian, Twilight cuts in to meet his target face-to-face for the first time. Can Twilight find some way to endear himself to the inscrutable Donovan?',
        '2022-04-05',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/spy-x-family-vol-7.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        115,
        'Spy × Family, Vol. 8',
        'Tatsuya Endo',
        'Action, Spy Comedy',
        'Yor is assigned to be a bodyguard for a mafia family on a cruise ship by the secret organization Garden. But with Lloyd and Anya also on board thanks to a giveaway they won, Yor is starting to have doubts about her secret life as an assassin…',
        '2022-09-20',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/spy-x-family-vol-8.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        115,
        'Spy × Family, Vol. 9',
        'Tatsuya Endo',
        'Action, Spy Comedy',
        'Yor’s on assignment and finds herself up against a gang of assassins on board a luxury cruiser. Meanwhile, Loid and Anya each discover that bombs have been planted throughout the ship! Will their best efforts be enough to save the vessel?',
        '2023-03-21',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/spy-x-family-vol-9.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        115,
        'Spy × Family, Vol. 10',
        'Tatsuya Endo',
        'Action, Spy Comedy',
        'As a child, [REDACTED] lived an unremarkable life with his parents, playing war games with his friends and quarreling with his father. It never occurred to young [REDACTED] that the life he’d taken for granted might one day end…',
        '2023-10-17',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/spy-x-family-vol-10.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        115,
        'Spy × Family, Vol. 11',
        'Tatsuya Endo',
        'Action, Spy Comedy',
        'Threatened by Yor’s relationship with Melinda Desmond, Anya gets serious about her own friendship scheme. On the way to a museum field trip, however, she and her class become the target of activists looking to free their political allies…',
        '2024-03-19',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/spy-x-family-vol-11.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        115,
        'Spy × Family, Vol. 12',
        'Tatsuya Endo',
        'Action, Spy Comedy',
        'Anya’s friendship scheme seems to be taking a turn for the better in the aftermath of the failed hijacking. Meanwhile, Operation Strix and Loid’s true identity are in danger—a mole has been uncovered and has gone underground. Will Loid and his allies be able to catch this double agent before all is lost?',
        '2024-08-06',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/spy-x-family-vol-12.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        116,
        'Fullmetal Alchemist, Vol. 1',
        'Hiromu Arakawa',
        'Adventure, Dark Fantasy, Steampunk',
        'Alchemy: the mystical power to alter the natural world; something between magic, art and science. When two brothers, Edward and Alphonse Elric, dabbled in this power to grant their dearest wish, one of them lost an arm and a leg…and the other became nothing but a soul locked into a body of living steel. Now Edward is an agent of the government, a slave of the military-alchemical complex, using his unique powers to obey orders…even to kill. Except his powers aren''t unique. The world has been ravaged by the abuse of alchemy. And in pursuit of the ultimate alchemical treasure, the Philosopher''s Stone, their enemies are even more ruthless than they are…',
        '2005-05-03',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/fullmetal-alchemist-vol-1.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        116,
        'Fullmetal Alchemist, Vol. 2',
        'Hiromu Arakawa',
        'Adventure, Dark Fantasy, Steampunk',
        'There are many types of alchemy in the world. Edward''s commanding officer, "Flame Alchemist" Roy Mustang, can control fire. Shou Tucker, the "Sewing-Life Alchemist," specializes in the most difficult alchemy of all...biological transmutation, the ability to alter the tissue of living things. But no matter what their power, alchemists are still human. And when a mysterious killer begins stalking state alchemists, no one can escape his vengeance...',
        '2005-07-05',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/fullmetal-alchemist-vol-2.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        116,
        'Fullmetal Alchemist, Vol. 3',
        'Hiromu Arakawa',
        'Adventure, Dark Fantasy, Steampunk',
        'Accompanied by their bodyguard, Alex Louis Armstrong, our heroes seek out their closest childhood friend, Winry Rockbell, to fix their battered "auto-mail" bodyparts. Soon their quest for the Philosopher''s Stone takes them to the great central library, where the Stone''s formula may be hidden...if the mysterious figure named Lust doesn''t get there first! But the secret of the Philosopher''s Stone may be even more frightening than the beings who guard it...',
        '2005-09-13',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/fullmetal-alchemist-vol-3.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        116,
        'Fullmetal Alchemist, Vol. 4',
        'Hiromu Arakawa',
        'Adventure, Dark Fantasy, Steampunk',
        'Trapped and injured in a secret alchemical laboratory, Edward Elric is at the mercy of his enemies, Lust and Envy. But they don''t want him dead...they have other plans for him. As the laboratory goes up in flames, the brothers find themselves back at square one, with only an inkling of the massive scale of the Philosopher''s Stone conspiracy. But then, Lieutenant Colonel Maes Hughes uncovers a shocking secret...',
        '2005-11-15',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/fullmetal-alchemist-vol-4.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        116,
        'Fullmetal Alchemist, Vol. 5',
        'Hiromu Arakawa',
        'Adventure, Dark Fantasy, Steampunk',
        'Ed, Alphonse and their mechanic Winry go south in search of Izumi Curtis, the master alchemist who taught the brothers how to use alchemy. But in the boomtown of Rush Valley, an encounter with a pickpocket turns them down a different path in search of an auto-mail blacksmith whose handiwork is the best that Winry has ever seen. Then the action flashes back to the past to show how Ed and Alphonse first learned alchemy...',
        '2006-01-17',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/fullmetal-alchemist-vol-5.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        116,
        'Fullmetal Alchemist, Vol. 6',
        'Hiromu Arakawa',
        'Adventure, Dark Fantasy, Steampunk',
        'The origin of the Elric Brothers! Once, Edward and Alphonse Elric were willing to do anything to become alchemists. But when they tried to use their newfound skills to resurrect their dead mother, they broke a taboo and encountered something more terrifying than death itself. Now, hardened by years of military training, Edward and Alphonse have returned to the woman who first taught them alchemy...but can she help them, or even forgive them?',
        '2006-03-21',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/fullmetal-alchemist-vol-6.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        116,
        'Fullmetal Alchemist, Vol. 7',
        'Hiromu Arakawa',
        'Adventure, Dark Fantasy, Steampunk',
        'Where did Alphonse Elric go during the few short minutes he was wiped from existence, body and soul? From a secret lair in the city of Dublith, a group of outcasts kidnaps Alphonse to find the alchemical secrets of his creation! It''s up to Ed (and a certain housewife) to go into the Devil''s Nest and rescue his brother. But the criminals of the Devil''s Nest aren''t exactly human either. Now, Al must fight a homunculus--an artificial human being--and the streets of Dublith will run red with blood...',
        '2006-05-16',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/fullmetal-alchemist-vol-7.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        116,
        'Fullmetal Alchemist, Vol. 8',
        'Hiromu Arakawa',
        'Adventure, Dark Fantasy, Steampunk',
        'The raid on the Devil''s Nest becomes a slaughter, as government troops--led by the Führer President himself, King Bradley--exterminate the half-human forces of the Homunculus Greed. But will Ed and Al survive the battle unchanged? As Greed is sent to meet his maker, foreign travelers arrive in Amestris, having crossed the great desert from the eastern country of Xing. Their names are Mei and Ling, and they''ve come for the Philosopher''s Stone...and a secret even the Elric brothers never imagined...',
        '2006-07-18',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/fullmetal-alchemist-vol-8.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        116,
        'Fullmetal Alchemist, Vol. 9',
        'Hiromu Arakawa',
        'Adventure, Dark Fantasy, Steampunk',
        'Ed, Al and Winry return to Central Command, but only bad news greets the Fullmetal Alchemist and his friends. Lieutenant Colonel Maes Hughes has been murdered--and Second Lieutenant Maria Ross is the prime suspect! While Maria awaits an uncertain fate in jail, the living suit of armor bearing the soul of serial killer "Barry the Chopper" breaks free of the military and goes on a rampage. Now, the mysterious Homunculi must come out of the shadows to deal with the mess before their monstrous conspiracy is exposed. But for Colonel Mustang, Maes Hughes''s former best friend, it''s not about the truth; it''s about revenge...',
        '2006-09-19',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/fullmetal-alchemist-vol-9.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        116,
        'Fullmetal Alchemist, Vol. 10',
        'Hiromu Arakawa',
        'Adventure, Dark Fantasy, Steampunk',
        'Barry the Chopper, the psychopathic killer whose soul is encased in a suit of armor, has been captured by Colonel Mustang''s troops. Fearing he will reveal the Philosopher''s Stone conspiracy, Gluttony and Lust decide to kill him, using Barry''s own original soulless body to track him down! Though Colonel Mustang has anticipated their moves and set up an ambush, Gluttony and Lust prove too powerful and easily fight their way through to Barry, who is being protected by Al and Lieutenant Hawkeye. In a terrible battle, a badly injured Colonel Mustang sacrifices all in a last-ditch attempt to stop Lust!',
        '2006-11-21',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/fullmetal-alchemist-vol-10.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        116,
        'Fullmetal Alchemist, Vol. 11',
        'Hiromu Arakawa',
        'Adventure, Dark Fantasy, Steampunk',
        'Ed returns to Resemboul and meets his father Hohenheim for the first time in many years. Although his father is happy to see him, Ed harbors intense feelings of resentment for being all but abandoned many years ago. However, anger gives way to intrigue as Ed and Al discover an important fact about the human transmutation ritual they attempted years before. What they thought was a partial resurrection of their mother was something else entirely--a revelation that could change their destiny forever.',
        '2007-01-16',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/fullmetal-alchemist-vol-11.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        116,
        'Fullmetal Alchemist, Vol. 12',
        'Hiromu Arakawa',
        'Adventure, Dark Fantasy, Steampunk',
        'The hunters become the hunted when the Elric brothers and Prince Lin set a trap for the homunculus with the insatiable appetite--Gluttony! On another front, state politics are shaken up when a horrifying truth about Führer President King Bradley is revealed--and Colonel Roy Mustang is right there to capitalize on the situation.',
        '2007-03-20',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/fullmetal-alchemist-vol-12.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        116,
        'Fullmetal Alchemist, Vol. 13',
        'Hiromu Arakawa',
        'Adventure, Dark Fantasy, Steampunk',
        'In the midst of a heated battle, Ed and Prince Lin of Xing are swallowed whole by the homunculus Gluttony. Will they survive the depths of Gluttony''s gullet like Jonah inside the whale, or has Al lost his brother for good? And the political power structure of the military may be irreparably shattered when Colonel Mustang confronts Führer President King Bradley with his horrifying suspicion that Bradley is a homunculous!',
        '2007-04-15',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/fullmetal-alchemist-vol-13.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        116,
        'Fullmetal Alchemist, Vol. 14',
        'Hiromu Arakawa',
        'Adventure, Dark Fantasy, Steampunk',
        'Ed and Al come face to face with the "father" of the homunculi, who just so happens to be a dead ringer for their own father, Van Hohenheim--a resemblance too uncanny for coincidence. And later, when the allure of immortality proves to be too much for Prince Lin of Xin, he lets Greed take over...literally!',
        '2007-08-21',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/fullmetal-alchemist-vol-14.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        116,
        'Fullmetal Alchemist, Vol. 15',
        'Hiromu Arakawa',
        'Adventure, Dark Fantasy, Steampunk',
        'The horrors of the Ishbalan campaign occurred years before Ed became a state alchemist, and had serious repercussions, which set the tone for the complicated dealings of present-day state politics. Lieutenant Hawkeye reluctantly tells Ed all the dread details of the role Colonel Mustang and the other state alchemists played in this tragic event.',
        '2007-12-18',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/fullmetal-alchemist-vol-15.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        116,
        'Fullmetal Alchemist, Vol. 16',
        'Hiromu Arakawa',
        'Adventure, Dark Fantasy, Steampunk',
        'The brothers pursue fugitive May Chang to solve the mystery of why their alchemical powers were rendered inert while she and Scar continued to be able to wield them. Meanwhile, Scar enlists some unlikely help to delve into the secrets of his brother''s alchemical knowledge. And the newest, most horrifying homunculus makes an appearance...!',
        '2008-03-18',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/fullmetal-alchemist-vol-16.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        116,
        'Fullmetal Alchemist, Vol. 17',
        'Hiromu Arakawa',
        'Adventure, Dark Fantasy, Steampunk',
        'A homunculus manages to breach impenetrable Fort Briggs, and the Elric brothers discover a terrible alchemical secret that pervades every corner of the world as they know it! Meanwhile, Major Kimblee and a ruthless General Raven make Major General Olivier Mira Armstrong an offer she can''t refuse... Whose side is she on, really? And how far is she willing to go?',
        '2008-10-21',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/fullmetal-alchemist-vol-17.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        116,
        'Fullmetal Alchemist, Vol. 18',
        'Hiromu Arakawa',
        'Adventure, Dark Fantasy, Steampunk',
        'Automail engineer Winry is captured and held hostage to force Edward to do her captor''s bidding. Hawkeye discovers the disturbing truth about President Bradley''s son. Our heroes have fortuitous and not-so-fortuitous reunions with old friends and enemies. And multiple intrigues and double-crosses ensue as some plot to save the world while others scheme to destroy it.',
        '2009-05-19',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/fullmetal-alchemist-vol-18.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        116,
        'Fullmetal Alchemist, Vol. 19',
        'Hiromu Arakawa',
        'Adventure, Dark Fantasy, Steampunk',
        'Ed''s clever plan to take out an enemy leaves him severely injured... Can he cheat death? One of our friends discovers the ironic secret behind Scar''s brother''s transmutation notes. And Major General Armstrong meets with evil homunculus President Bradley. Whose side is she on again...?',
        '2009-07-21',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/fullmetal-alchemist-vol-19.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        116,
        'Fullmetal Alchemist, Vol. 20',
        'Hiromu Arakawa',
        'Adventure, Dark Fantasy, Steampunk',
        'Betrayal and double-crossing are the order of the day. Greed, Pride and Envy prove to be formidable enemies, but one homunculus seems to be having pangs of--could it be?--conscience. Ominous news spreads quickly about a mysterious portal. Will this gateway help the Elric brothers regain their natural bodies? And will the gigantic underground transmutation circle be completed, leading to a major regime change? Plus, a moving reunion between Al and someone from his past!',
        '2009-09-15',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/fullmetal-alchemist-vol-20.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        116,
        'Fullmetal Alchemist, Vol. 21',
        'Hiromu Arakawa',
        'Adventure, Dark Fantasy, Steampunk',
        'A diabolical trap is set for President Bradley... If he is assassinated, a power vacuum will open that Mustang and his allies will be more than happy to fill. Then, while Ed is reunited with someone from his past, Al is separated from his body--his proxy armor body! Now who is filling his heavy metal shoes...?',
        '2009-11-17',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/fullmetal-alchemist-vol-21.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        116,
        'Fullmetal Alchemist, Vol. 22',
        'Hiromu Arakawa',
        'Adventure, Dark Fantasy, Steampunk',
        'Having consumed Gluttony''s powers, Pride may now be too much to handle for Ed and his allies. Their only chance could be the help of Al and Hohenheim, but will Ed trust his estranged father long enough for their plan to work? And back at Central City, Mustang and his team have started their attack. But does the army have a dangerous trick up its sleeve…?',
        '2010-01-19',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/fullmetal-alchemist-vol-22.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        116,
        'Fullmetal Alchemist, Vol. 23',
        'Hiromu Arakawa',
        'Adventure, Dark Fantasy, Steampunk',
        'As the battle for Central City rages on, Alphonse faces off against Pride and Kimblee with the aid of a Philosopher''s Stone. Can he come up with a plan to take down these two dangerous foes? Meanwhile, Ed and his friends run into Envy below the city. When Roy Mustang learns the truth about Hughes''s murder, will he be consumed by hatred and do the unthinkable...?',
        '2010-07-20',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/fullmetal-alchemist-vol-23.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        116,
        'Fullmetal Alchemist, Vol. 24',
        'Hiromu Arakawa',
        'Adventure, Dark Fantasy, Steampunk',
        'Hohenheim finally gets his chance to stop the mysterious homunculus "father" who rules over Central City. Will Hohenheim''s surprise be enough to defeat the most powerful homunculus of them all? And when King Bradley makes a triumphant return, will the battle turn in the military''s favor...?',
        '2011-01-18',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/fullmetal-alchemist-vol-24.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        116,
        'Fullmetal Alchemist, Vol. 25',
        'Hiromu Arakawa',
        'Adventure, Dark Fantasy, Steampunk',
        'As Greed and King Bradley continue their battle, the mysterious homunculus “father” makes his move under Central City. In order to achieve his objectives, he will need to force Mustang to make an unthinkable choice. Meanwhile, Alphonse has the chance to regain his own body, but the sacrifice to do so may be too much.',
        '2011-06-07',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/fullmetal-alchemist-vol-25.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        116,
        'Fullmetal Alchemist, Vol. 26',
        'Hiromu Arakawa',
        'Adventure, Dark Fantasy, Steampunk',
        'With all the pieces now in his possession, the homunculus "father" executes his master plan as Edward and the others watch in horror. When the dust settles, the entire world has been reshaped. With the help of Hohenheim, the Elric brothers lauch a desperate final attack, but is it all too late...?',
        '2011-09-20',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/fullmetal-alchemist-vol-26.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        116,
        'Fullmetal Alchemist, Vol. 27',
        'Hiromu Arakawa',
        'Adventure, Dark Fantasy, Steampunk',
        'With the help of Hohenheim and their allies, the Elric brothers launch a desperate final attack against the homunculus “father.” But to claim victory, some may have to make the ultimate sacrifice. And when the dust clears, will a happy ending await our favorite characters in the final volume of Fullmetal Alchemist?',
        '2011-12-20',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/fullmetal-alchemist-vol-27.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        117,
        'Hunter x Hunter, Vol 1: The Day of Departure',
        'Yoshihiro Togashi',
        'Adventure, Fantasy, Martial Arts',
        'Gon might be a country boy, but he has high aspirations. Despite his Aunt Mito''s protests, Gon decides to follow in his father''s footsteps and become a legendary Hunter. The Hunter hopefuls begin their journey by storm-tossed ship, where Gon meets Leorio and Kurapika, the only other applicants who aren''t devastated by bouts of seasickness.
	Having survived the terrors of the high seas, Gon and his companions now have to prove their worth in a variety of tests in order to find the elusive Exam Hall. And once they get there, will they ever leave alive...?',
        '2005-04-05',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/hunter-x-hunter-vol-1.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        117,
        'Hunter x Hunter, Vol 2: A Struggle in the Mist',
        'Yoshihiro Togashi',
        'Adventure, Fantasy, Martial Arts',
        'Gon and his friends Leorio and Kurapika have more to worry about than just the Hunter Exam--their fellow applicants are deadly serious. Hisoka, the mad magician, nearly kills them in a mock test and Killua reveals that appearances can be deceiving.
	Then there are the tests, which prove to be as varied as they are difficult. The picky proctors of the second exam demand the applicants perform culinary feats of wonder, and it takes the intervention of the President of the Hunter Association Review Board to convince them to let anyone pass at all!',
        '2005-05-03',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/hunter-x-hunter-vol-2.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        117,
        'Hunter x Hunter, Vol 3: Resolution',
        'Yoshihiro Togashi',
        'Adventure, Fantasy, Martial Arts',
        'Gon and his teammates have been challenged by a group of criminals hired by the Hunter Association. Gon wins with wits, and Kurapika''s red-eyed rage assures a victory. But Leorio is all out of luck, and loses precious time for his team. It''s up to Killua to save the day with a gruesome display of his assassin skills. With time running out, it takes ingenuity and brute force to beat the clock and the test.
	The fourth exam finds the team stranded on an island for a battle royale. Can Gon get the best of Hisoka, or will he be...eliminated?',
        '2005-07-05',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/hunter-x-hunter-vol-3.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        117,
        'Hunter x Hunter, Vol 4: End Game',
        'Yoshihiro Togashi',
        'Adventure, Fantasy, Martial Arts',
        'The fourth exam rages on as the Hunter hopefuls try to gain points by stealing each other''s badges. Gon, Kurapika, and Leorio fall into a trap set for another applicant and must face a pit full of poisonous snakes. When Leorio is bitten, Gon braves the snakes to snatch the antidote and a badge!
	Finally, the friends reach the end of the exams and the ultimate "reverse tournament"--the winner of each round automatically passes the Hunter exam, but the defeated keep competing against each other until the last candidate standing fails the exam. Killing an opponent means immediate failure--will Killua''s rage stand in the way of his dream to become a Hunter?',
        '2005-09-06',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/hunter-x-hunter-vol-4.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        117,
        'Hunter x Hunter, Vol 5: Family Matters',
        'Yoshihiro Togashi',
        'Adventure, Fantasy, Martial Arts',
        'Gon''s new friend Killua may have run away from home, but that doesn''t mean his family is willing to let him leave. Killua''s parents sent his older brother Illumi to keep an eye on him during the Hunter Exam, and now Illumi has convinced Killua to return to the family business of assassination. Gon is convinced that Killua must have been brainwashed, and sets out with Leorio and Kurapika to make an intervention. But before the newly licensed Hunters can try to talk some sense into Killua, they have to make it past the unstoppable guard beast that is trained to eat all visitors!',
        '2005-11-8',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/hunter-x-hunter-vol-5.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        117,
        'Hunter x Hunter, Vol 6: Nen Sense',
        'Yoshihiro Togashi',
        'Adventure, Fantasy, Martial Arts',
        'Gon and Killua have split off from the rest of the group to spend the next six months training at Heavens Arena. But despite the skills they came in with, the friends are quickly outmatched by another young fighter who can access the mysterious power called "Nen." Nobody will hire a Nen-less Hunter, so Gon and Killua are determined to learn quickly. Do they have what it takes to become Nen masters?',
        '2006-01-03',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/hunter-x-hunter-vol-6.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        117,
        'Hunter x Hunter, Vol 7: Nen Combatant',
        'Yoshihiro Togashi',
        'Adventure, Fantasy, Martial Arts',
        'Gon and Killua are diligently studying the ways of Nen with master Wing at Heavens Arena. When Gon successfully completes the Nen teachings, he also passes the final (and secret) test of the Hunter Exam. But more importantly, Hisoka has finally deigned to accept Gon''s challenge! Can Gon get close enough to pay Hisoka back for the favor on Zevil Island, or will the insane magician send Gon home in pieces?',
        '2006-03-07',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/hunter-x-hunter-vol-7.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        117,
        'Hunter x Hunter, Vol 8: The Island',
        'Yoshihiro Togashi',
        'Adventure, Fantasy, Martial Arts',
        '',
        '2006-05-02',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/hunter-x-hunter-vol-8.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        117,
        'Hunter x Hunter, Vol 9: Shadow Beasts',
        'Yoshihiro Togashi',
        'Adventure, Fantasy, Martial Arts',
        'The day of the great auction arrives, but all the goods have gone missing! It turns out that the mafia learned of the Spiders'' plans and sent their top ten fighters to take care of things. These "Shadow Beasts" whisked away the auction items to safety, and the dread Spiders are hunting them down. With all this distraction and some questionable help from Hisoka, Kurapika gets closer to vengeance against the Spiders. But when the fight comes down to a battle to the death with one of the strongest members of the troupe, will Kurapika''s hidden powers be enough to ensure victory?',
        '2006-07-05',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/hunter-x-hunter-vol-9.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        117,
        'Hunter x Hunter, Vol 10: Fakes, Swindles, and the Old Switcheroo',
        'Yoshihiro Togashi',
        'Adventure, Fantasy, Martial Arts',
        'Gon''s mighty adventure in search of his father continues, and this time he is forced to pawn his own Hunter license to raise some cash. Gon and his posse chance upon a silent auction bazaar along the way and meet a stranger named Zepile, who introduces them to the seedy world of rare item appraisal. But the real trickery lies in Nobunaga''s effort to recruit Gon to join the Troupe!',
        '2006-09-05',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/hunter-x-hunter-vol-10.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        117,
        'Hunter x Hunter, Vol 11: Next Stop: Meteor City—The Junkyard of the World',
        'Yoshihiro Togashi',
        'Adventure, Fantasy, Martial Arts',
        'Gon, Killua, Leorio and Kurapika are finally reunited. Kurapika tells the gang that he made a Nen covenant to strengthen his ability by setting limits on it--all for the bargain price of his death if he ever uses Chain Jail against anyone who''s not a Spider. Meanwhile, the Mafia is researching the members of the mysterious and deadly Troupe, but even the most foolproof database contains no information on them. But there''s only one place where goons can avoid registration: Meteor City, the junkyard of the world!',
        '2006-11-07',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/hunter-x-hunter-vol-11.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        117,
        'Hunter x Hunter, Vol 12: September 4th: Part 2',
        'Yoshihiro Togashi',
        'Adventure, Fantasy, Martial Arts',
        'The Spiders unravel the clues that will bring them ever closer to Kurapika''s identity. Meanwhile, Kurapika''s desire for revenge is rekindled when he learns that the Spiders are still alive. And though the bounty on the Spiders has been withdrawn, Gon persuades Killua to help Kurapika awhile longer, if only to bring the cycle of killing to an end. Then, during a mad chase through the crowded streets of Yorknew, the Spiders capture Gon and Killua again! Will Kurapika and Leorio be able to set them free? And will Kurapika finally get his revenge?',
        '2007-01-02',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/hunter-x-hunter-vol-12.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        117,
        'Hunter x Hunter, Vol 13: September 10th',
        'Yoshihiro Togashi',
        'Adventure, Fantasy, Martial Arts',
        'Hunters Gon and Killua have fallen into the clutches of the sinister gang known as the Spiders. Luckily, the Hunters'' friend Kurapika has captured the Spiders'' ringleader and proposed a hostage exchange. Will the Spiders agree to the plan? Meanwhile, a multi-trillionaire named Battera has been buying up copies of the super-rare video game Greed Island, which may contain clues about Gon''s father''s whereabouts. More importantly, Battera has been hiring Hunters to play the game for him! Could this be Gon''s chance to enter the legendary game?',
        '2007-03-06',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/hunter-x-hunter-vol-13.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        117,
        'Hunter x Hunter, Vol 14: The Secret of Greed Island',
        'Yoshihiro Togashi',
        'Adventure, Fantasy, Martial Arts',
        'The multi-trillionaire Battera hires Gon and Killua to play the Greed Island video game for him, just as the two had hoped. But when they enter the game and head to a nearby town, they stumble onto one of the game''s dark secrets. Greed Island isn''t just a game--it has real-life consequences that can spell life or death for the players involved. And it isn''t long before the Spiders enter the game themselves!',
        '2007-05-01',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/hunter-x-hunter-vol-14.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        117,
        'Hunter x Hunter, Vol 15: Progress',
        'Yoshihiro Togashi',
        'Adventure, Fantasy, Martial Arts',
        'Gon and Killua are so incompetent at fighting the monsters on Greed Island that a Hunter named Biscuit has taken pity and offered to coach them in the use of their Nen powers. But the clock is ticking, for a violent player known as "the Bomber" has a plan to get his hands on all but ten of the item cards in one fell swoop.',
        '2007-07-03',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/hunter-x-hunter-vol-15.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        117,
        'Hunter x Hunter, Vol 16: Face-Off',
        'Yoshihiro Togashi',
        'Adventure, Fantasy, Martial Arts',
        'Gon and friends are settling into Greed Island and slowly beginning to understand the strange mechanics of this "video game" world. They gain enough clues from the NPC townspeople to finally get their quest: They must drive Razor and the 14 Devils out of town by beating them at sporting events. The first event--dodge ball! Except in this game if you don''t dodge--you die!!',
        '2007-09-04',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/hunter-x-hunter-vol-16.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        117,
        'Hunter x Hunter, Vol 17: Three-Way Struggle',
        'Yoshihiro Togashi',
        'Adventure, Fantasy, Martial Arts',
        'In an unexpected turn of events, Gon, Killua, and their sometime enemy Hisoka pull off a stunning victory in a heated game of deadly dodge ball, working together to defeat Razor and his 14 Devils. Meanwhile, a group of rival Hunters zap out for a meeting with the billionaire benefactor who has hired numerous hunters, including Gon, to solve the Greed Island game. There they make a shocking discovery that may very well make all of their struggles meaningless!',
        '2007-11-06',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/hunter-x-hunter-vol-17.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        117,
        'Hunter x Hunter, Vol 18: Chance Encounter',
        'Yoshihiro Togashi',
        'Adventure, Fantasy, Martial Arts',
        'Killua and Biscuit take on two Bombers in a fisticuff competition, and during the fight, Biscuit reveals her true shocking form! Meanwhile, Gon is set on getting revenge on Genthru no matter what the cost--including his own body parts! Afterwards a strange event is triggered due to Gon having 99 cards--it''s a multiple-choice quiz! But just what is the quiz about, and more importantly what can the prize possibly be?!',
        '2008-01-01',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/hunter-x-hunter-vol-18.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        117,
        'Hunter x Hunter, Vol 19: NGL',
        'Yoshihiro Togashi',
        'Adventure, Fantasy, Martial Arts',
        'Welcome to the country of NGL (Neo-Green Life), a unique place led by an eco-group that''s totally against any kind of technology! No metal, synthetic material or modern tools are allowed, and death is considered "nature''s will." But a secret and powerful drug cartel operates within the country, and when the queen of a colony of huge insects eats the cartel thugs, her offspring begin to exhibit unnatural signs of aggression! When Gon and friends arrive on the scene, will they too end up in the belly of the insect queen?',
        '2008-03-04',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/hunter-x-hunter-vol-19.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        117,
        'Hunter x Hunter, Vol 20: Weakness',
        'Yoshihiro Togashi',
        'Adventure, Fantasy, Martial Arts',
        'Deep in the heart of the land of NGL (Neo-Green Life), Gon and Killua have one month to train if they hope to beat their powerful foe Knuckle! But first they need to increase their baseline stamina just to get to his level. Gon discovers that his windup leaves something to be desired--it sucks up all his energy until he passes out! Meanwhile, Biscuit confronts Killua about a serious flaw in his fighting ability--one that could cost them everything!',
        '2008-05-06',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/hunter-x-hunter-vol-20.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        117,
        'Hunter x Hunter, Vol 21: Reunion',
        'Yoshihiro Togashi',
        'Adventure, Fantasy, Martial Arts',
        'The Chimera Ant king is born, bursting from the stomach of the queen--a violent birth for a violent being. He makes his first move on the neighboring country by manipulating its dictator to summon all the citizens to a ceremony at the capital. There he plans to Nen-baptize them, which will kill 99 percent of the population. The remaining one percent will have their Nen awakened, thus providing a healthy snack for the new king that not only tastes good but greatly increases his power. Can Gon and Killua find a way to stop this brutal Ant king?',
        '2008-07-01',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/hunter-x-hunter-vol-21.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        117,
        'Hunter x Hunter, Vol 22: 8: Part 1',
        'Yoshihiro Togashi',
        'Adventure, Fantasy, Martial Arts',
        'Having lost their queen, the Chimera Ants are spreading beyond their native homeland to establish their own colonies. Some attack Meteor City, and the group of assassins known as the Spiders, are called home to fend off the invasion. Meanwhile, in the Republic of East Gorteau, Gon and Killua realize that entire populations of towns are going missing. They decide to find out what''s happening and try to stop it, but Gon soon realizes he''s not alone, and whoever''s following him is not friendly!',
        '2008-09-02',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/hunter-x-hunter-vol-22.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        117,
        'Hunter x Hunter, Vol 23: 6: Part 1',
        'Yoshihiro Togashi',
        'Adventure, Fantasy, Martial Arts',
        'Killua is under attack!! Confronted with a sniper that''s shooting Flea-Bullets from afar, Killua must predict where the next shot will hit or fall victim to the fleas that are draining all his blood. But there are more surprises in store as other snipers aim to take a shot at him. Being a human dartboard was not on today''s to-do list! Meanwhile, Gon''s silent stalker finally reveals himself...with a proposition Gon never expected!',
        '2008-11-04',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/hunter-x-hunter-vol-23.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        117,
        'Hunter x Hunter, Vol 24: 1: Part 4',
        'Yoshihiro Togashi',
        'Adventure, Fantasy, Martial Arts',
        'While the King is preoccupied with playing Gungi, Gon and the other Hunters sneak closer and closer to their target. They get a lucky break when an unforeseen accident results in the deactivation of Neferpitou''s En, making the defenses surrounding the castle temporarily vulnerable. The Extermination team readies for their showdown, but with only a few days left before the "selection," will they be in time to save the citizens from certain death?!',
        '2009-01-06',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/hunter-x-hunter-vol-24.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        117,
        'Hunter x Hunter, Vol 25: Charge',
        'Yoshihiro Togashi',
        'Adventure, Fantasy, Martial Arts',
        'As the midnight hour nears, all the Hunters are rarin'' to go! With some surprising allies on their side, they launch their blitz against the ruthless Ants. While Chairman Netero is past his prime, don''t count this old man out! He''s got a trick or two up his sleeve for his battle with the King. But an unexpected turn of events reveals a side of the King that no one could have predicted...',
        '2009-03-03',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/hunter-x-hunter-vol-25.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        117,
        'Hunter x Hunter, Vol 26: We Meet Again',
        'Yoshihiro Togashi',
        'Adventure, Fantasy, Martial Arts',
        'Killua''s uneasiness about the Ants wasn''t so far-fetched after all! When unforeseen incidents set the Hunters back in their showdown with the King and his Royal Guards, everyone has to scramble to get back on track! Can the Hunters regain their advantage against an enemy that''s way more than they bargained for…?!',
        '2010-01-05',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/hunter-x-hunter-vol-26.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        117,
        'Hunter x Hunter, Vol 27: Name',
        'Yoshihiro Togashi',
        'Adventure, Fantasy, Martial Arts',
        'The Hunters are getting beaten further and further into a corner by the powerful Chimera Ant King''s Royal Guards. With teamwork on their side, they just may be able to overcome these impossible odds. But when they make sacrifices to save each other, it just might cost them the bigger battle at hand!',
        '2011-03-01',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/hunter-x-hunter-vol-27.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        117,
        'Hunter x Hunter, Vol 28: Regeneration',
        'Yoshihiro Togashi',
        'Adventure, Fantasy, Martial Arts',
        'Netero has struck a deal with the Chimera Ant King: if the King can defeat him, Netero will reveal the King''s true name. Netero is determined to keep fighting, but his attacks have no effect on the terrifyingly powerful King. Will Netero''s ultimate attack, the Guanyin Bodhisattva: Zero, break through the King''s defenses, or will he be forced to take even more desperate measures?',
        '2012-09-04',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/hunter-x-hunter-vol-28.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        117,
        'Hunter x Hunter, Vol 29: Memory',
        'Yoshihiro Togashi',
        'Adventure, Fantasy, Martial Arts',
        'Having fused with his royal guards, the Chimera Ant King arises more powerful than ever, but with no memory of his past. Now all bets are off, as friends and foes alike scramble to deal with the immensely powerful King. When Gon realizes how much devastation the war with the Chimera Ants has caused, he spends all his Nen power on a final, desperate gambit. It may give him the strength he needs...but at what cost?',
        '2013-01-01',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/hunter-x-hunter-vol-29.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        117,
        'Hunter x Hunter, Vol 30: Answer',
        'Yoshihiro Togashi',
        'Adventure, Fantasy, Martial Arts',
        'All survivors gather for the final showdown between the Hunters and the Chimera Ants. But nothing is simple anymore. Loyalties on both sides are tested as humans prove themselves as ruthless as the Ants themselves. And as the Ant King’s memory returns, he finds himself unable to stop thinking about one insignificant human, the blind Gungi player Komugi…',
        '2013-05-07',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/hunter-x-hunter-vol-30.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        117,
        'Hunter x Hunter, Vol 31: Joining the Fray',
        'Yoshihiro Togashi',
        'Adventure, Fantasy, Martial Arts',
        'The time has come for the Hunter Association to choose a new chairman, but it’s shaping up to be anything but a clean election. While the world’s Hunters descend into dirty politics, Gon remains hospitalized in critical condition. Killua knows of a way to save him, but it will mean facing his deadly family of assassins…and the deadliest and strangest of them all, Killua’s little sibling Alluka…',
        '2013-12-03',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/hunter-x-hunter-vol-31.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        117,
        'Hunter x Hunter, Vol 32: Total Defeat',
        'Yoshihiro Togashi',
        'Adventure, Fantasy, Martial Arts',
        'As the Hunter elections reach the moment of decision, Killua closes in on the hospital where Gon lies in a coma. Can he and his terrifyingly powerful sister Alluka reach Gon in time? If they do, Gon will have a chance to fulfill the dream that drove him to become a Hunter in the first place: reuniting with his father, Ging!',
        '2014-04-01',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/hunter-x-hunter-vol-32.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        117,
        'Hunter x Hunter, Vol 33: Threats',
        'Yoshihiro Togashi',
        'Adventure, Fantasy, Martial Arts',
        'The journey to the Dark Continent begins! Chairman Netero’s son Beyond has a dream to explore the dangerous land of the Dark Continent. Many have made trips there and almost everyone has disappeared or died! But he’s not alone in his desire to explore this strange land—the Hunter Association has their own plan. And where do Gon and his friends fit into all this mess?',
        '2017-03-07',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/hunter-x-hunter-vol-33.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        117,
        'Hunter x Hunter, Vol 34: Battle to the Death',
        'Yoshihiro Togashi',
        'Adventure, Fantasy, Martial Arts',
        'It''s the fight everyone''s been waiting for—Hisoka versus Chrollo! Robbed of his chance to fight Chrollo before, Hisoka''s been itching to take on the former leader of the Phantom Troupe for a long time, and that day has finally come. With both combatants armed with incredible powers, it''s a thrilling battle that defies the imagination! Find out which of these two titans wins!',
        '2018-03-06',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/hunter-x-hunter-vol-34.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        117,
        'Hunter x Hunter, Vol 35: Ship of Fools',
        'Yoshihiro Togashi',
        'Adventure, Fantasy, Martial Arts',
        'On their voyage to the Dark Continent, the Hunters get tangled up in a war of royal succession. The 14 princes of Kakin, protected by Nen-powered Guardian Beasts, must assassinate one another until only a single heir survives. Infiltrating as bodyguards, the Hunters join this deadly game of intrigue. But the most dangerous prince may be the one they least suspect...',
        '2019-03-05',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/hunter-x-hunter-vol-35.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        117,
        'Hunter x Hunter, Vol 36: Balance',
        'Yoshihiro Togashi',
        'Adventure, Fantasy, Martial Arts',
        'The princes begin to move against each other as the Succession War continues on the Whale Ship when Second Prince Camilla attempts to assassinate First Prince Benjamin. Meanwhile, something fishy is going on in Thirteenth Prince Marayam’s room. The Spiders appear and make their move as well! Will Kurapika be able to keep up with the madness and murders taking place on the ship?!',
        '2019-08-06',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/hunter-x-hunter-vol-36.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        117,
        'Hunter x Hunter, Vol 37: Escape',
        'Yoshihiro Togashi',
        'Adventure, Fantasy, Martial Arts',
        'As Kurapika fights to protect Prince Woble in the Kakin war of succession, trouble is brewing on the lower tiers of the Whale Ship. Those tiers are ruled by the Mafia, and the crime families have their own agendas in the war. Meanwhile, the new Nen users are primed to use their powers for destruction—especially the fearsomely gifted Prince Tserriednich!',
        '2023-10-03',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/hunter-x-hunter-vol-37.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        118,
        '20th Century Boys, Vol. 1',
        'Naoki Urasawa',
        'Mystery, Science Fiction, Thriller',
        'For Kenji, a simple convenience store manager who once dreamed of becoming a rock ''n'' roll musician, a host of memories from his past come rushing back when one of his childhood friends mysteriously commits suicide. Could this new death be related to the rise of a bizarre new cult that''s been implicated in several other murders and disappearances? Determined to dig deeper, Kenji reunites with some of his old buddies in the hope of learning the truth behind it all.',
        '2009-02-17',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/20th-century-boys-vol-1.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        118,
        '20th Century Boys, Vol. 2',
        'Naoki Urasawa',
        'Mystery, Science Fiction, Thriller',
        'The Friend, an enigmatic cult leader who plans to destroy the world, declares, "The cosmos has begun choosing those who are true friends." Meanwhile, horrifying incidents are taking place: the emergence of a mysterious virus, the revelations of a man on the run... Kenji tries to find out who this Friend is, but the answer is still far ahead. The footsteps of doom slowly creep closer and a shadow falls over the city...',
        '2009-04-21',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/20th-century-boys-vol-2.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        118,
        '20th Century Boys, Vol. 3',
        'Naoki Urasawa',
        'Mystery, Science Fiction, Thriller',
        'It turns out that the Friend''s plan to destroy the world was dreamed up long ago by a group of boys playing "good guys against bad guys"...And now, the only one who can stop this diabolical plot from succeeding is the one who came up with it--Kenji!
	Kenji races home and picks up the newspaper: sure enough, the mystery microbe has hit London. He thinks back over everything that has happened and what he and his childhood friends dug up, and is forced to face the unbelievable truth--someone really is putting into motion the story Kenji made up as a child, and people are dying because of it!',
        '2009-06-16',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/20th-century-boys-vol-3.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        118,
        '20th Century Boys, Vol. 4',
        'Naoki Urasawa',
        'Mystery, Science Fiction, Thriller',
        'Kenji wrote "The Book of Prophecy" in his boyhood. Now this childish fantasy has become the scenario for the Friend''s fiendish plot to destroy mankind. Kenji goes underground and waits for a chance to fight back.
	Meanwhile, the evil organization is closing in on a man called Shogun in the ganglands of Bangkok. The mystery grows deeper, the fear more intense, as we near the final battle at the turn of the century... Is there really any way to save the world from annihilation?',
        '2009-08-18',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/20th-century-boys-vol-4.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        118,
        '20th Century Boys, Vol. 5',
        'Naoki Urasawa',
        'Mystery, Science Fiction, Thriller',
        'The giant robot has already been built and now awaits the Great Awakening... With the Friend''s identity still a mystery, the countdown to the apocalypse continues, day by day, minute by minute--for on December 31, 2000, humanity will meet its final hour.
	Hoping to get as many people who knew about their group''s emblem involved in their clandestine efforts, Kenji''s crew reaches out to their childhood antagonists: the twins Yanbo and Mabo. Back when they were kids, Yanbo and Mabo terrorized Kenji and company to no end. As adults, and with a crisis looming, will the evilest brothers in history now fight on the side of good?',
        '2009-10-20',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/20th-century-boys-vol-5.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        118,
        '20th Century Boys, Vol. 6',
        'Naoki Urasawa',
        'Mystery, Science Fiction, Thriller',
        'Fourteen years after Bloody New Year''s Eve brought the world to the brink of extinction, Neo Tokyo in the year 2014 has fully recovered and become a thriving, multiethnic metropolis. Kanna has survived the chaos and is now 17 years old--and has just stumbled upon a terrible truth that may change her destiny.
	Meanwhile, at a maximum security prison ten kilometers out in the middle of Tokyo Bay, a young manga artist learns firsthand the chilling downsides of the world he now inhabits. Things go from bad to almost unbearable when he''s thrown into solitary confinement right near one of the prison''s most notorious inmates. Has all hope been lost, or will this mysterious prisoner offer the frightened artist his only true shot at escape?',
        '2009-12-15',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/20th-century-boys-vol-6.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        118,
        '20th Century Boys, Vol. 7',
        'Naoki Urasawa',
        'Mystery, Science Fiction, Thriller',
        'Out in the middle of Tokyo Bay, a man called Shogun is trying to break out of Umihotaru Prison, a maximum-security island fortress, so he can save the world. Accompanied by a frightened young manga artist, these two men are prepared to risk everything as their daring escape plan grows deadlier by the minute. However, the prison authorities will do whatever it takes to return Shogun and his reluctant companion to custody.
	Shogun''s ultimate goal: Tokyo, where a girl he calls the "final hope" lives, but a murder in Kabuki-cho has triggered a chain reaction of terror. Can Shogun reveal the truth about the false peace created by the Friends? And what are the facts behind the disaster that took place in the final moments of the 20th century?!',
        '2010-02-16',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/20th-century-boys-vol-7.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        118,
        '20th Century Boys, Vol. 8',
        'Naoki Urasawa',
        'Mystery, Science Fiction, Thriller',
        'What really happened on Bloody New Year''s Eve? Kenji, Otcho and Maruo have just driven their dynamite-loaded truck under the robot…where they see what a poor relation to the giant robot they dreamed up in their childhoods it actually is: just two legs with caterpillar treads, held together by an enormous hot air balloon, with cloth hanging down to disguise the underside!
	Meanwhile, at the meeting of the government''s crisis control committee, Manjome Inshu unveils the Friend''s benevolent plan to distribute worldwide a vaccine against the virus being spread by the robot. At the same time, the Friends will contribute a monument they were building for their headquarters to serve as a blockade against the robot. The Friends are saving the day! Or are they?',
        '2010-05-25',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/20th-century-boys-vol-8.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        118,
        '20th Century Boys, Vol. 9',
        'Naoki Urasawa',
        'Mystery, Science Fiction, Thriller',
        'The year is 2014, and Neo Tokyo is completely under the control of the Friend. Kanna has decided to stand up and avenge Kenji--will she be able to muster up enough support for her cause? Kanna makes her way to a mafia-operated casino and quickly finds herself at a high stakes table. Is she lucky (and smart) enough to turn the odds in her favor at the bizarre and fast-paced game of Rabbit Nabokov?
	While Kanna marshals her forces, Koizumi Kyoko experiences true horror at the reeducation camp known as Friend Land. Going back in time in their "Virtual World," she meets Kenji and his pals as boys in 1971 and sees something that is strictly taboo: the Friend''s childhood face! Will she live to report back on the Friend''s identity?',
        '2010-06-15',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/20th-century-boys-vol-9.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        118,
        '20th Century Boys, Vol. 10',
        'Naoki Urasawa',
        'Mystery, Science Fiction, Thriller',
        'It appears that Kanna''s ambitious gamble has paid off as the leaders of the local Thai and Chinese mafias agree to both call a truce and offer to back her up. This doesn''t sit too well with Yukiji, though, who is furious that Kanna would risk her life in such a brazen way. But one thing seems certain: when it comes to fighting the Friends, there''s no limit to how far Kanna will go.
	Meanwhile, Koizumi Kyoko begins following Kanna in an attempt to tell her about everything she learned while at Friend Land. Her behavior, however, does not go unnoticed by the Friends, and a menacing dream navigator suddenly appears to inform Kyoko that she will need to go to Friend World for further reeducation. Luckily for Kyoko, there are no immediate spaces available, but will she have enough time to get help from Kanna and Yoshitsune before her number is called?',
        '2010-08-17',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/20th-century-boys-vol-10.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        118,
        '20th Century Boys, Vol. 11',
        'Naoki Urasawa',
        'Mystery, Science Fiction, Thriller',
        'Is the Friend really Kanna''s father?! Will she still be able to stand up and fight, despite this anguishing news? Meanwhile, Koizumi Kyoko and Sadakiyo have gotten away from the Dream Navigators by the skin of their teeth, but as Yoshitsune once warned, these people will chase you to the ends of the earth… With Kanna in shock over the truth of her paternity, will she have the strength to go and rescue Koizumi?
	Also, back in the summer of 2002, Mon-chan succeeded in tracking down Sadakiyo and got him to commit to paper the truth about the Friend''s identity and his actions. But to prove his loyalty to his trusted Friend, Sadakiyo took measures to ensure that the "Mon-chan Memo" stayed hidden. What exactly was "the Lie of 1970" and how far will the Dream Navigators go to prevent it from being revealed?',
        '2010-10-19',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/20th-century-boys-vol-11.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        118,
        '20th Century Boys, Vol. 12',
        'Naoki Urasawa',
        'Mystery, Science Fiction, Thriller',
        'Will 2015 bring an end to human history?! An urgent but mysterious messsage left by her mother Kiriko in 2002 finally reaches Kanna. But where is Kiriko, who developed the germ warfare weapons used on Bloody New Year''s Eve, and what is she doing now? Memories of New Years past flood the minds of Kenji''s friends and family. Will Yoshitsune''s clandestine actions eventually prove fruitful, or are they doomed to repeat the tragedies of the year 2000?
	Meanwhile, Otcho and Kakuta are busily trying to track down Kiriko''s former colleague, Dr. Yamane. Unexpectedly, their search leads them to the very neighborhood that Otcho, Kenji, Maruo and the rest of their childhood pals grew up in. Can a visit to their old school shed new light on a bizarre incident that happened when they were all in the sixth grade?',
        '2010-12-21',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/20th-century-boys-vol-12.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        118,
        '20th Century Boys, Vol. 13',
        'Naoki Urasawa',
        'Mystery, Science Fiction, Thriller',
        'The Friend is dead. As the news spreads around the world, the members of the Friends'' executive committee are faced with a dilemma: Is it all over, or will the events predicted in the New Book of Prophecy still be carried out? Otcho insists that things are not over at all, and that is exactly what his old nemesis—Number 13—tells the fractious Friends'' committee, where quite a few members are prepared to call it quits. Soon thereafter, certain members begin disappearing, one after another.Also, Otcho relays to Kanna what he learned about her mother, Kiriko. In 2003, Kiriko appeared at Dr. Yamane''s laboratory just as he was developing his deadliest virus yet. The two lab partners would work in tandem, with Yamane developing a new virus and Kiriko contributing a vaccine. But was Dr. Yamane simply being naïve, or did he realize that he was helping to create the means for the Friends to annihilate 99 percent of the world''s population in the year 2015?!',
        '2011-02-15',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/20th-century-boys-vol-13.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        118,
        '20th Century Boys, Vol. 14',
        'Naoki Urasawa',
        'Mystery, Science Fiction, Thriller',
        'As the entire planet grieves over the death of their beloved Friend, the remaining members of his inner circle continue to silence any and all dissenters. Dream Navigator Takasu believes that once they locate Kiriko—Kanna''s mother and Kenji''s older sister—Manjome Inshu will finally be in a position to control the entire world. However, Manjome hasn''t been the same since their Friend''s passing. Will he be able to set his doubts aside and continue with the Friend''s grand scheme?
	Meanwhile, Kanna and company take advantage of the lax security following the Friend''s passing and break into Friend Land. Their objective: to reenter the Virtual World. Feeling that Kanna''s too emotionally involved, though, Yoshitsune decides to enter the game with Koizume Kyoko instead—a decision that doesn''t sit too well with Koizumi. With Kanna prepared to terminate the game should things go bad, Yoshitsune and Koizumi journey back to the summer of 1971, but is it the real 1971 or just another one of the Friend''s fabrications?',
        '2011-04-19',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/20th-century-boys-vol-14.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        118,
        '20th Century Boys, Vol. 15',
        'Naoki Urasawa',
        'Mystery, Science Fiction, Thriller',
        'Sorting through the volumes of research his dearly departed mentor left behind, a young priest, recently returned to Rome, stumbles across a mysterious (and potentially dangerous) book that prophesizes the end of the world. Uncertain as to the text''s true meaning, Brother Luciano''s search quickly leads him to a startling revelation: the Friends may have operatives inside the Vatican, and the young priest''s life is most likely now in danger.
	Around the globe, the mysterious and deadly virus continues to spread as the death toll mounts. However, Kanna, Otcho and Yoshitsune have another concern: despite what is being reported in the media, several people have claimed to see the Friend alive and walking the streets of Tokyo. But what does this bode for the pope''s visit to Japan and the 2015 World Exposition in Tokyo?',
        '2011-06-21',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/20th-century-boys-vol-15.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        118,
        '20th Century Boys, Vol. 16',
        'Naoki Urasawa',
        'Mystery, Science Fiction, Thriller',
        'Contrary to what his actions as an adult have led Kenji and his pals to believe, back when they were children, Fukube really wanted to be their friend. Fukube even went so far as to let them read all the latest manga magazines he diligently purchased in the hope of winning their friendship. Yet despite all this, Fukube still felt like an outsider. Fostering a sense of superiority toward all the other children around him, how did Fukube''s actions as a little boy serve as an indication of the kind of man he would eventually become?
	Next, the clock is rolled forward to the third year of the Friendship Era, a frightening time in which the virus has decimated most of the world''s population, and the vaccine is available only to a lucky few. Tokyo has been quarantined behind a giant wall that is patrolled by both the Global Defense Forces and the Friend''s secret police, and yet while life on the inside is made to resemble Kenji''s childhood from the 1960s, the world beyond the wall is a desolate wasteland. Two young siblings come to the aid of an injured man who has managed to break through the barricade, and his name is Otcho!',
        '2011-08-09',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/20th-century-boys-vol-16.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        118,
        '20th Century Boys, Vol. 17',
        'Naoki Urasawa',
        'Mystery, Science Fiction, Thriller',
        'It is the third year of the Friendship Era. Darkness covers the earth, and the world is under the control of evil. The Friend has become President of the World, and he reigns from within the enclosed walls of Tokyo City. Most people believe in the Friend, but hidden below the surface is a small ray of hope. Someone known as the Ice Queen is calling for the people to rise up, and she has deemed August 20 the day to take up arms... But can anyone really stop this nightmare?',
        '2011-10-11',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/20th-century-boys-vol-17.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        118,
        '20th Century Boys, Vol. 18',
        'Naoki Urasawa',
        'Mystery, Science Fiction, Thriller',
        'Far, far from Tokyo, a man approaches the checkpoint at the Northern Border... Everyone north of the gate is dead, but here he comes on a motorbike with a guitar strapped to his back. Who is this man who calls himself Yabuki Joe, and why does he break out in song? Is he a Messiah here to save the people, or is he just a deluded nut?',
        '2011-12-20',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/20th-century-boys-vol-18.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        118,
        '20th Century Boys, Vol. 19',
        'Naoki Urasawa',
        'Mystery, Science Fiction, Thriller',
        'The man with the guitar heads for Tokyo and arrives at a rough-and-tumble border town with an ominous-looking checkpoint. Only those who have a pass may go through, and those who try to get by without one are summarily shot. Many have tried, and many are buried nearby. Who can change this horrific situation and get through the checkpoint? And who or what could be waiting on the other side?',
        '2012-02-21',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/20th-century-boys-vol-19.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        118,
        '20th Century Boys, Vol. 20',
        'Naoki Urasawa',
        'Mystery, Science Fiction, Thriller',
        'There once was a hero who stood against evil. He sacrificed himself to save the world, and everyone believed he died on Bloody New Year’s Eve. But eighteen years later, when the entire world is under the control of the enigmatic figure known as the Friend, the hero comes back! Kenji is back and is heading for Tokyo, where the Friend is preparing his next horrific plan. Meanwhile, Kanna and the rest of Kenji’s group make their move toward the final battle! Could it finally be time for justice to rise once again?',
        '2012-04-17',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/20th-century-boys-vol-20.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        118,
        '20th Century Boys, Vol. 21',
        'Naoki Urasawa',
        'Mystery, Science Fiction, Thriller',
        'There once was a boy who imagined the end of the world. It was just a child’s game… but not anymore! The Friend is carrying out his plan for the extermination of the human race—all according to his predictions. And the man who survived Bloody New Year’s Eve is heading toward Tokyo. The boys are coming back together one by one. The time is come. This is the countdown to the final battle.',
        '2012-07-17',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/20th-century-boys-vol-21.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        118,
        '20th Century Boys, Vol. 22',
        'Naoki Urasawa',
        'Mystery, Science Fiction, Thriller',
        'The time has come. The Friend reveals all about his conspiracy and declares that he shall destroy the world within seven days. Kanna plans a music festival to evacuate people to the Expo venue, which is the only place the dictator holds sacred and the only place safe from destruction. While the 20th Century Boys race toward the final battle, Kenji is coming back to Tokyo!!',
        '2012-09-18',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/20th-century-boys-vol-22.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        119,
        'Monster: The Perfect Edition, Vol. 1',
        'Naoki Urasawa',
        'Crime, Mystery, Psychological Thriller',
        'Johan is a cold and calculating killer with a mysterious past, and brilliant Dr. Kenzo Tenma is the only one who can stop him! Conspiracy and serial murder open the door to a compelling, intricately woven plot in this masterwork of suspense.
	Everyone faces uncertainty at some point in their lives. Even a brilliant surgeon like Kenzo Tenma is no exception. But there’s no way he could have known that his decision to stop chasing professional success and instead concentrate on his oath to save peoples’ lives would result in the birth of an abomination. The questions of good and evil now take on a terrifyingly real dimension.
	Years later, in Germany during the tumultuous post-reunification period, middle-aged childless couples are being killed one after another. The serial killer’s identity is known. The reasons why he kills are not. Dr. Tenma sets out on a journey to find the killer’s twin sister, who may hold some clues to solving the enigma of the “Monster.”',
        '2014-07-15',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/monster-vol-1.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        119,
        'Monster: The Perfect Edition, Vol. 2',
        'Naoki Urasawa',
        'Crime, Mystery, Psychological Thriller',
        'Johan is a cold and calculating killer with a mysterious past, and brilliant Dr. Kenzo Tenma is the only one who can stop him! Conspiracy and serial murder open the door to a compelling, intricately woven plot in this masterwork of suspense.
	Dr.Tenma has fallen into a trap set by Johan and is now wanted by the police as a serial killer. While narrowly evading the police dragnet, Tenma pursues Johan in an attempt to prove his own innocence and prevent another murder, edging closer to the Monster by tracing his secret past.
	As the only person who knows what Johan is, Tenma searches for Nina, who has been captured by neo-Nazis. His investigation leads him to uncover a horrific fact: the ultra-rightists are conspiring to set Johan up as a second Adolf Hitler!',
        '2014-10-21',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/monster-vol-2.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        119,
        'Monster: The Perfect Edition, Vol. 3',
        'Naoki Urasawa',
        'Crime, Mystery, Psychological Thriller',
        'Johan is a cold and calculating killer with a mysterious past, and brilliant Dr. Kenzo Tenma is the only one who can stop him! Conspiracy and serial murder open the door to a compelling, intricately woven plot in this masterwork of suspense.
	Could Johan have a dual personality, like Jekyll and Hyde? Tenma calls on Dr. Gillen, an authority on criminal psychology, to psychoanalyze Johan. But Dr. Gillen secretly concludes that it is not Johan but Tenma who has committed all the serial murders. Dr. Gillen then tries to lure Tenma into various traps, intending to use him in his own experiments.
	Karl, a student at Munich University, visits a blind billionaire every week to read books to him as a way to pay for school. One day he encounters another young man named Johan who once did the same job for the billionaire. From that point on, strange events continue to befall Karl. Who is this young man named Johan? Is he the Johan that we know?',
        '2015-01-20',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/monster-vol-3.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        119,
        'Monster: The Perfect Edition, Vol. 4',
        'Naoki Urasawa',
        'Crime, Mystery, Psychological Thriller',
        'Johan is a cold and calculating killer with a mysterious past, and brilliant Dr. Kenzo Tenma is the only one who can stop him! Conspiracy and serial murder open the door to a compelling, intricately woven plot in this masterwork of suspense.
	Schwald, the most influential person in the state of Bayern, now trusts Johan fully and makes him his right-hand man. Johan could be setting himself up as the wonder boy of the German financial world.
	Meanwhile, a private detective working for Schwald investigates the mysterious events happening around the man and senses something massive and evil lurking behind it all. His investigation pits him against a terrible monster—are Johan’s plans going to come to light?
	Although Johan knows that Tenma wants to kill him, he pursues a quiet life. But what does he see in a children’s book that suddenly causes him to burst into tears?',
        '2015-04-21',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/monster-vol-4.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        119,
        'Monster: The Perfect Edition, Vol. 5',
        'Naoki Urasawa',
        'Crime, Mystery, Psychological Thriller',
        'Johan is a cold and calculating killer with a mysterious past, and brilliant Dr. Kenzo Tenma is the only one who can stop him! Conspiracy and serial murder open the door to a compelling, intricately woven plot in this masterwork of suspense.
	“Once upon a time, there lived a monster without a name. He wanted a name very badly. So one day he made up his mind to set out on a journey to find a name.”
	How could this strange Czech children’s story have upset Johan so much? Does the book hold any clues to the mystery of Johan’s birth? One mystery leads to another as events unfold.
	The border police spot Tenma when he tries to smuggle himself into the Czech Republic to look for Johan’s mother. With the help of Grimmer, a freelance journalist, Tenma manages a narrow escape. Though the two men part without discussing what brought them together, Grimmer is also deeply interested in the same thing Tenma is looking for—511 Kinderheim, which once existed in East Germany.
	The story moves to the streets of Prague…',
        '2015-06-21',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/monster-vol-5.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        119,
        'Monster: The Perfect Edition, Vol. 6',
        'Naoki Urasawa',
        'Crime, Mystery, Psychological Thriller',
        'Johan is a cold and calculating killer with a mysterious past, and brilliant Dr. Kenzo Tenma is the only one who can stop him! Conspiracy and serial murder open the door to a compelling, intricately woven plot in this masterwork of suspense.
	Tenma learns that ten years ago, a woman lived in an old apartment house in downtown Prague with twin children, above a sign with three frogs. The neighbors also tell him about the Czech secret police and a questionable fire. Could the twins have been Johan and Anna?
	Meanwhile, Suk, a young detective in the Prague Police Department, meets a beautiful young woman named Anna in a bar. Suk also crosses paths with Tenma as a new terror looms over them.
	BKA chief inspector Lunge, now convinced of Johan’s involvement in the serial murders, comes to Prague to find out what Johan really is. He learns that an agent of the Czech secret police created the strange picture book The Nameless Monster, which seems to have deeply affected Johan in his childhood. Lunge manages to locate the “Red Rose Mansion” that inspired the author of the book. There, behind a thickly plastered wall, he discovers an old door and the true horrors that lay behind it!',
        '2015-10-20',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/monster-vol-6.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        119,
        'Monster: The Perfect Edition, Vol. 7',
        'Naoki Urasawa',
        'Crime, Mystery, Psychological Thriller',
        'Johan is a cold and calculating killer with a mysterious past, and brilliant Dr. Kenzo Tenma is the only one who can stop him! Conspiracy and serial murder open the door to a compelling, intricately woven plot in this masterwork of suspense.
	Although Eva bears an unfathomable hatred for Tenma, she is the only person who can testify as a witness to prove his innocence. She stubbornly refuses to do so until a discussion with Dr. Reichwein brings back old memories of her time with Tenma.
	With those thoughts come memories of three gunshots, and that it was Johan who Eva saw that night! Meanwhile, the evil hand of Roberto inches steadily closer to Eva with the intent to kill…
	Tenma, Nina and Johan all find themselves heading for the one place that holds the key to the mystery—the “Red Rose Mansion.” What really happened there and why? Who is Franz Bonaparta? Will the secret of the birth of the Monster ever be revealed?',
        '2016-01-16',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/monster-vol-7.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        119,
        'Monster: The Perfect Edition, Vol. 8',
        'Naoki Urasawa',
        'Crime, Mystery, Psychological Thriller',
        'Johan is a cold and calculating killer with a mysterious past, and brilliant Dr. Kenzo Tenma is the only one who can stop him! Conspiracy and serial murder open the door to a compelling, intricately woven plot in this masterwork of suspense.
	"The key to the birth of this monster must be in my memory!" Nina remains in Prague hoping the experience will help her recall what happened in her childhood. At long last, it all comes flooding back—what happened to the young Nina and Johan? What occurred at the Red Rose Mansion?
	Johan never listens to anyone, never gives anyone anything. No one''s desires ever interest him. What could his final goal possibly be, and what made him such a monster? As the mysterious truth is gradually revealed, what will happen next?',
        '2016-04-19',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/monster-vol-8.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        119,
        'Monster: The Perfect Edition, Vol. 9',
        'Naoki Urasawa',
        'Crime, Mystery, Psychological Thriller',
        'Johan is a cold and calculating killer with a mysterious past, and brilliant Dr. Kenzo Tenma is the only one who can stop him! Conspiracy and serial murder open the door to a compelling, intricately woven plot in this masterwork of suspense.
	Once upon a time, a monster in disguise lived in a peaceful little town in a peaceful little valley. The monster cut all ties to evil and began helping the people of the town. But one day, some devilish messengers came to visit. The town was suddenly enveloped in a miasma of fear, and the people began to kill each other. The messengers had come to the town with one goal in mind: to capture the monster named Franz Bonaparta!
	How can a real person become nothing more than fiction? By eliminating everyone who has ever known them, everyone who has ever known of their past—by becoming the only one in the world who knows of their existence.
	One man attempted to do this, trying to commit the perfect suicide. But he failed to wipe out all traces of his former life, and in this failure, he became the nameless Monster.',
        '2016-07-19',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/monster-vol-9.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        120,
        'Haikyu!!, Vol. 1: Hinata and Kageyama',
        'Haruichi Furudate',
        'Comedy, Coming-of-age, Sports',
        'After losing his first and last volleyball match against Tobio Kageyama, “the King of the Court,” Shoyo Hinata swears to become his rival after graduating middle school. But what happens when the guy he wants to defeat ends up being his teammate?!',
        '2016-07-05',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/haikyu-vol-1.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        120,
        'Haikyu!!, Vol. 2: The View from the Top',
        'Haruichi Furudate',
        'Comedy, Coming-of-age, Sports',
        'After proving themselves to be the ultimate combination in their practice match against Kei Tsukishima, Kageyama and Hinata are finally allowed to join the club! Hinata’s true power—to perfectly time his spikes with his eyes closed—is awakened, and nothing can seem to stop this crazy setter-spiker duo. Now their skills are about to be put to the test at a practice game against one of Kageyama’s former teammates from middle school, Tohru Oikawa.',
        '2016-08-02',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/haikyu-vol-2.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        120,
        'Haikyu!!, Vol. 3: Go, Team Karasuno!',
        'Haruichi Furudate',
        'Comedy, Coming-of-age, Sports',
        'Karasuno has successfully defeated Tohru Oikawa and Aoba Johsai in their practice match, but the team’s future doesn’t look so bright. The match uncovered serious holes in Karasuno’s defense, which would be fatal in a real game! What they need is a defense expert, a libero, to cover their holes for them. It turns out Karasuno does have a libero named Yu Nishinoya, but he was suspended for one week for violent behavior! And he’s even shorter than Hinata!',
        '2016-09-06',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/haikyu-vol-3.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        120,
        'Haikyu!!, Vol. 4: Rivals!',
        'Haruichi Furudate',
        'Comedy, Coming-of-age, Sports',
        'The training camp kicks off with a bang! Hinata and his teammates train their hearts out in preparation for the practice game against Nekoma, but they’ll need to polish their receiving skills if they want to win. After all their hard work, the moment they’ve all been waiting for finally arrives—the revival of the long-standing rivalry between the Cats and the Crows! And Nekoma’s starting setter looks vaguely familiar…',
        '2016-10-04',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/haikyu-vol-4.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        120,
        'Haikyu!!, Vol. 5: Inter-High Begins!',
        'Haruichi Furudate',
        'Comedy, Coming-of-age, Sports',
        'After Karasuno loses all of their practice games against Nekoma, the cracks in Karasuno’s teamwork are more apparent than ever! With Inter-High qualifiers looming over them, Hinata, Kageyama and the rest of the team will have to work hard to be able to stand a chance. But with two of the top four schools in their qualifier block, Karasuno’s chances look slim. How will they overcome this challenge when just thinking about their second opponent, Date Tech, makes Karasuno’s ace, Asahi Azumane, tremble in fear?',
        '2011-11-01',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/haikyu-vol-5.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        120,
        'Haikyu!!, Vol. 6: Setter Battle!',
        'Haruichi Furudate',
        'Comedy, Coming-of-age, Sports',
        'After having overcome the Iron Wall of Date Tech, it’s finally time for Karasuno to have their rematch with Aoba Johsai! Kageyama and Karasuno claimed victory in the practice match, but how will they fare in a real game? Tensions run high when Tohru Oikawa gears up to crush Kageyama once and for all.',
        '2016-12-06',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/haikyu-vol-6.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        120,
        'Haikyu!!, Vol. 7: Evolution',
        'Haruichi Furudate',
        'Comedy, Coming-of-age, Sports',
        'The Inter-High match between Karasuno and Aoba Johsai continues. Star setter Tohru Oikawa has figured out the secret behind Kageyama and Hinata’s quick sets and has them on the ropes! When Kageyama loses his cool, he ends up getting benched and is subbed out by none other than third year Koushi Sugawara! Will Karasuno’s new approach be enough for them to seize control of the game and win?',
        '2017-01-03',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/haikyu-vol-7.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        120,
        'Haikyu!!, Vol. 8: Former Lonely Tyrant',
        'Haruichi Furudate',
        'Comedy, Coming-of-age, Sports',
        'The Inter-High match between Karasuno and Aoba Johsai continues. Karasuno has dragged the game into a third set and is struggling to keep up their momentum. In a desperate move, Coach Ukai decides to bring out Tadashi Yamaguchi as a pinch server! Could this be the push Karasuno needs to keep the team’s hopes alive and beat Aoba Johsai?',
        '2017-02-07',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/haikyu-vol-8.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        120,
        'Haikyu!!, Vol. 9: Desire',
        'Haruichi Furudate',
        'Comedy, Coming-of-age, Sports',
        'Motivated by their heartbreaking loss to Aoba Johsai, Karasuno now works towards a new goal—the Spring Tournament! The team gears up for a trip to Tokyo for a training camp with some of the top teams in Tokyo, including Nekoma, but there’s something they need to do first…pass their finals! Hinata, Kageyama, Nishinoya and Tanaka are all at risk of not being allowed to go. What are they going to do?!',
        '2017-03-07',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/haikyu-vol-9.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        120,
        'Haikyu!!, Vol. 10: Moonrise',
        'Haruichi Furudate',
        'Comedy, Coming-of-age, Sports',
        'Hinata boldly declares that he won’t close his eyes for the freak quick anymore, but Kageyama isn’t having any of it. The two of them fight, setting the entire team back in the practice game. Now, having come face-to-face with how much better all the Tokyo teams are than them, Karasuno will either step up their game and evolve into a new team or crumble under the pressure.',
        '2017-04-04',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/haikyu-vol-10.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        120,
        'Haikyu!!, Vol. 11: Above',
        'Haruichi Furudate',
        'Comedy, Coming-of-age, Sports',
        'The Tokyo training camp is halfway done, and Karasuno is starting to see some results from all their extra practice. The new version of the Freak Quick just isn’t working out, however. Looking for new ways to fight in the air, Hinata goes to Fukurodani’s ace, Kotaro Bokuto, for some help.',
        '2017-05-02',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/haikyu-vol-11.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        120,
        'Haikyu!!, Vol. 12: The Tournament Begins!',
        'Haruichi Furudate',
        'Comedy, Coming-of-age, Sports',
        'Thanks to their practice games with Tokyo’s powerhouse teams, Karasuno now has a whole new arsenal of weapons at their disposal. Hinata and Kageyama’s new quick set is also starting to come together! The Spring Tournament preliminaries are about to begin, and Karasuno starts their first official game with the hopes of turning all their frustrations and losses into victories!',
        '2017-06-06',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/haikyu-vol-12.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        120,
        'Haikyu!!, Vol. 13: Playground',
        'Haruichi Furudate',
        'Comedy, Coming-of-age, Sports',
        'Karasuno fights their way through the preliminaries and wins, earning them a spot in the October qualifier rounds of the Spring Tournament. Their first opponent is a team of partyers from Johzenji whose motto is “Play hard”! They are a highly unorthodox team that improvises crazy attacks on the fly, leaving Karasuno baffled about how to counter them!',
        '2017-07-04',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/haikyu-vol-13.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        120,
        'Haikyu!!, Vol. 14: Quitter''s Battle',
        'Haruichi Furudate',
        'Comedy, Coming-of-age, Sports',
        'It’s the middle of the quarterfinal round of the Spring Tournament Qualifiers, and Karasuno’s captain, Daichi Sawamura, is injured! With their most reliable player out of the game, the only one who can replace him is…Chikara Ennoshita?! This volume also includes the bonus one-shot chapter “Nisekyu!!”—a collaboration with the author of Nisekoi!',
        '2017-08-01',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/haikyu-vol-14.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        120,
        'Haikyu!!, Vol. 15: Destroyer',
        'Haruichi Furudate',
        'Comedy, Coming-of-age, Sports',
        'Thanks to Ennoshita’s efforts, Karasuno defeats Wakutani Minami and advances to the semifinals of the Miyagi Prefecture qualifier tournament. Their next opponent will be whoever wins the Aoba Johsai vs. Date Tech game! Will it be Bluecastle, led by the prefecture’s number one setter, Tohru Oikawa? Or will it be Date Tech and their newly rebuilt Iron Wall?',
        '2017-09-05',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/haikyu-vol-15.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        120,
        'Haikyu!!, Vol. 16: Ex-Quitter''s Battle',
        'Haruichi Furudate',
        'Comedy, Coming-of-age, Sports',
        'It’s Karasuno vs. Aoba Johsai for the Spring Tournament qualifier semifinals, and Aoba Johsai has the momentum at the end of the second set. Yamaguchi is sent out as a pinch server to turn the game around. Can he overcome the painful memories of his past failures and close out the set for Karasuno?!',
        '2017-10-03',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/haikyu-vol-16.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        120,
        'Haikyu!!, Vol. 17: Talent and Instinct',
        'Haruichi Furudate',
        'Comedy, Coming-of-age, Sports',
        'It’s the final set of the Spring Tournament qualifier semifinals, and Aoba Johsai has game point! With their backs against the wall yet again, Karasuno digs deep and throws their greatest efforts into one final rally. Will they be able to take the rally and overcome the Great King?!',
        '2017-11-07',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/haikyu-vol-17.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        120,
        'Haikyu!!, Vol. 18: Hope Is a Waxing Moon',
        'Haruichi Furudate',
        'Comedy, Coming-of-age, Sports',
        'Karasuno finally defeats their archnemesis Aoba Johsai and advances to the finals to face off against the perennial champions Shiratorizawa! The sheer power of super ace Ushijima has them on their heels, but Nishinoya’s determination gives Karasuno a glimmer of hope. Can Kurasano pull it together and put Shiratorizawa on the defensive?',
        '2017-12-05',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/haikyu-vol-18.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        120,
        'Haikyu!!, Vol. 19: Moon''s Halo',
        'Haruichi Furudate',
        'Comedy, Coming-of-age, Sports',
        'The second set of the Miyagi Prefecture qualifier tournament continues as Tsukishima and Nishinoya lead the defense against Shiratorizawa! The game heats up in a tense back-and-forth—both teams refusing to give way to the other. Which team will manage to get a break point and pull away from the stalemate first?!',
        '2018-01-02',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/haikyu-vol-19.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        120,
        'Haikyu!!, Vol. 20: Particular',
        'Haruichi Furudate',
        'Comedy, Coming-of-age, Sports',
        'The fourth set of the Miyagi Prefecture qualifier round finals is quite the nail-biter! Karasuno’s back is against the wall, and there’s no room left for error. Their middle blockers continue to give it all they’ve got as the tense back-and-forth continues, but towards the end of the set, Kageyama starts looking a little off…! With loss looming overhead, can Karasuno pull itself back together and win the game?!',
        '2018-02-06',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/haikyu-vol-20.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        120,
        'Haikyu!!, Vol. 21: A Battle of Concepts',
        'Haruichi Furudate',
        'Comedy, Coming-of-age, Sports',
        'The fifth set of the Miyagi Prefecture qualifier round finals continues. With Tsukishima out of the game, Karasuno’s defense starts to fall apart. However, the team’s determined to keep it together. With both opponents physically and mentally exhausted, which one will prevail and move on to nationals?',
        '2018-03-06',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/haikyu-vol-21.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        120,
        'Haikyu!!, Vol. 22: Land vs. Air',
        'Haruichi Furudate',
        'Comedy, Coming-of-age, Sports',
        'The semifinals of the Tokyo Area Qualifiers for the Spring Tournament have begun! It’s Nekoma vs. Fukurodani in a win-and-you’re-in match! Fukurodani’s ace, Bokuto, is in top form as he goes head-to-head with Nekoma’s defensive master, Yaku. Will the Cats be able to take down the Owls?!',
        '2009-04-03',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/haikyu-vol-22.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        120,
        'Haikyu!!, Vol. 23: The Ball''s Path',
        'Haruichi Furudate',
        'Comedy, Coming-of-age, Sports',
        'Nekoma’s defensive ace, Yaku, is removed from the court with an injury, leaving the whole team grasping at straws! Even with Nohebi stubbornly picking away at the hole Yaku left behind, Nekoma’s captain, Kuroo, continues to insist they have a chance at winning. Who will grab the last slot in the Spring Tournament? Will it be the Cats or the Snakes?!',
        '2018-05-01',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/haikyu-vol-23.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        120,
        'Haikyu!!, Vol. 24: First Snow',
        'Haruichi Furudate',
        'Comedy, Coming-of-age, Sports',
        'Karasuno has qualified for the Spring Tournament! The team buckles down to practice harder than ever, but their adviser, Takeda, immediately rushes in to announce that Kageyama has been invited to participate in the All-Japan Under 19 Youth Training Camp, while Tsukishima has been invited to a prefectural rookie training camp. Overflowing with jealousy at the unparalleled opportunities presented to his peers, Hinata takes it upon himself to get in on the action and crashes Tsukishima’s training camp.',
        '2018-06-05',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/haikyu-vol-24.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        120,
        'Haikyu!!, Vol. 25: Return of the King',
        'Haruichi Furudate',
        'Comedy, Coming-of-age, Sports',
        'Hinata may not have been allowed to participate in the Miyagi Prefecture Rookie Camp, but he’s determined to learn something from watching on the sidelines as a ball boy! Meanwhile, thanks to the other players at the All-Japan Youth Camp, Kageyama is starting to worry about how he’s interacting with his teammates! Then, with the Spring Tournament looming ever closer, Date Tech arrives at Karasuno for a practice game!',
        '2018-07-03',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/haikyu-vol-25.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        120,
        'Haikyu!!, Vol. 26: Battle Lines',
        'Haruichi Furudate',
        'Comedy, Coming-of-age, Sports',
        'The practice game with Date Tech continues, and Karasuno clumsily dances around their new techniques in an attempt to break through the Iron Wall. But will any of these techniques work when even the Freak Quick can’t? Then, time passes, the new year rolls around and the Spring Tournament begins!',
        '2018-08-07',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/haikyu-vol-26.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        120,
        'Haikyu!!, Vol. 27: An Opportunity Accepted',
        'Haruichi Furudate',
        'Comedy, Coming-of-age, Sports',
        'Round one of the Spring Tournament begins! Karasuno faces off against Tsubakihara Academy, a team that’s come to nationals for the second year in a row. Mistakes and problems pile up as the huge gymnasium begins to mess with Karasuno’s ability to navigate the court. Kageyama begins to acclimate to the new environment, but the Tsubakihara players aren’t pushovers…and they have a secret weapon!',
        '2018-09-04',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/haikyu-vol-27.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        120,
        'Haikyu!!, Vol. 28: Day 2',
        'Haruichi Furudate',
        'Comedy, Coming-of-age, Sports',
        'Karasuno wins their first match of the Spring Tournament! Hinata goes to watch Fukurodani and Nekoma play their games and runs into the other Little Giant from the All-Japan Youth Camp—Kamomedai High’s Korai Hoshiumi! Then the second day of the tournament begins, and the seeded teams join the fray!',
        '2018-10-02',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/haikyu-vol-28.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        120,
        'Haikyu!!, Vol. 29: Found',
        'Haruichi Furudate',
        'Comedy, Coming-of-age, Sports',
        'The game with Inarizaki heats up as Saeko Tanaka and her taiko drum crew arrive to cheer on Karasuno! The nation’s best setter, Atsumu Miya, has even Nishinoya wincing when he’s up to serve, and the Miya twins’ version of the Freak Quick puts Hinata and Kageyama’s to shame! Does Karasuno have any hope of beating this powerhouse and tournament favorite?!',
        '2018-11-06',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/haikyu-vol-29.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        120,
        'Haikyu!!, Vol. 30: Broken Heart',
        'Haruichi Furudate',
        'Comedy, Coming-of-age, Sports',
        'The Inarizaki vs. Karasuno game continues! With their own Freak Quick and on-the-fly plays, the Miya twins and Inarizaki make it clear that they are, in fact, the greatest contenders in the tournament. Meanwhile, Nekoma struggles through their own game against Sarukawa Tech. Will Nekoma and Karasuno make it through their games and keep the dream of the dumpster battle alive?',
        '2019-01-01',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/haikyu-vol-30.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        120,
        'Haikyu!!, Vol. 31: Hero',
        'Haruichi Furudate',
        'Comedy, Coming-of-age, Sports',
        'Inarizaki’s Atsumu Miya has found a target to pick on, and he’s racking up service aces off of…Nishinoya?! Even though Karasuno is falling deeper and deeper into a hole during the second set, it’s still slowly chipping away at Inarizaki’s momentum. Will Karasuno manage to turn the tables and keep the dream of the dumpster battle alive?',
        '2019-03-05',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/haikyu-vol-31.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        120,
        'Haikyu!!, Vol. 32: Pitons',
        'Haruichi Furudate',
        'Comedy, Coming-of-age, Sports',
        'Galvanized by Atsumu Miya’s selfless setting, Inarizaki gets back into a groove! But right when the Miya Twins think they’ve got Karasuno dead to rights, their attack is stopped by the last person anyone expected!',
        '2019-05-07',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/haikyu-vol-32.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        120,
        'Haikyu!!, Vol. 33: Monsters'' Ball',
        'Haruichi Furudate',
        'Comedy, Coming-of-age, Sports',
        'The final points between Karasuno and Inarizaki are tossed back and forth as both teams struggle to finish the other off and declare victory. But with time running out, will Karasuno be able to win the final set, or will Inarizaki send them packing?',
        '2019-07-02',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/haikyu-vol-33.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        120,
        'Haikyu!!, Vol. 34: Cats'' Claws',
        'Haruichi Furudate',
        'Comedy, Coming-of-age, Sports',
        'The long-awaited Dumpster Battle begins! Nekoma, known for its defense, shocks everyone by going with aggressive synchro attacks! Meanwhile, Tsukishima watches blocking master Kuroo effectively curb Karasuno’s assault and declares he can’t outdo him…at least, not on his own!',
        '2019-09-03',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/haikyu-vol-34.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        120,
        'Haikyu!!, Vol. 35: Birdcage',
        'Haruichi Furudate',
        'Comedy, Coming-of-age, Sports',
        'Day 3 of the Spring Tournament gets off to a calamitous start when Karasuno makes a critical mistake and loses the first set to Nekoma! In the second set, Karasuno tenaciously attacks while Nekoma pushes through the long and grueling rallies. Karasuno manages to build a slight lead, but Kenma’s plan slowly takes effect, and Hinata finds that he’s constantly out of position to attack.',
        '2019-11-05',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/haikyu-vol-35.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        120,
        'Haikyu!!, Vol. 36: I Win',
        'Haruichi Furudate',
        'Comedy, Coming-of-age, Sports',
        'Kenma Kozume has tried to keep Kageyama and Hinata contained in a birdcage, but they finally break free with a bold four set! Now that Hinata has added height to his arsenal, Nekoma brings out their own rookie tandem of giants—Lev Haiba and Sou Inuoka—to stop him! The Dumpster Battle dives into the final, climactic set… Who will come out on top, Hinata or Kozume?!',
        '2020-01-07',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/haikyu-vol-36.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        120,
        'Haikyu!!, Vol. 37: The Party''s Over',
        'Haruichi Furudate',
        'Comedy, Coming-of-age, Sports',
        'Kenma Kozume gives his all rally after rally, wishing that the game would go on forever. But unfortunately, the longtime dream of Nekoma and Karasuno’s Dumpster Battle on the national stage must come to an end. Who will win? Meanwhile, Kotaro Bokuto is getting hyped up for his next game against one of the top three aces in the nation, Kiryu!',
        '2020-03-03',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/haikyu-vol-37.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        120,
        'Haikyu!!, Vol. 38: Task Focus',
        'Haruichi Furudate',
        'Comedy, Coming-of-age, Sports',
        'It’s Bokuto versus Kiryu—two of the top hitters in the nation—in the quarterfinals of the Spring Tournament! Bokuto is playing better than ever, but Akaashi, lured into making a handful of critical mistakes, gets benched. Meanwhile, as Hinata prepares for his next game, he runs into the last person in the world he ever expected to meet!',
        '2020-05-05',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/haikyu-vol-38.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        120,
        'Haikyu!!, Vol. 39: Little Giants',
        'Haruichi Furudate',
        'Comedy, Coming-of-age, Sports',
        'It’s the Spring Tournament quarterfinals, and the two smallest hitters—Hinata and Hoshiumi—are already making the sparks fly! Kamomedai’s consistent and systematic blocking strategies have Hinata stymied, while Tsukishima’s cold and logical decision-making has Hoshiumi stuffed! It isn’t long before the game turns into a vicious back-and-forth battle between offense and defense!',
        '2020-07-07',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/haikyu-vol-39.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        120,
        'Haikyu!!, Vol. 40: Affirmation',
        'Haruichi Furudate',
        'Comedy, Coming-of-age, Sports',
        'With the game between Kamomedai and Karasuno seesawing back and forth, Azumane is left feeling guilty and useless with all his blocked shots. How will he get past Hirugami, who has learned how to shrug off the pressure and stay calm no matter what? Karasuno’s ace comes to a quiet realization and finally awakens to his true strength!',
        '2020-09-01',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/haikyu-vol-40.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        120,
        'Haikyu!!, Vol. 41: The Little Giant vs....',
        'Haruichi Furudate',
        'Comedy, Coming-of-age, Sports',
        'It’s the second game of day 3, the roughest part of the Spring Tournament schedule. Even though Karasuno has run away with set 2, Kamomedai’s focused, disciplined blocking doesn’t budge! Undeterred, Hinata keeps searching for new ways to get over that wall. But after all his efforts, disaster strikes!',
        '2020-11-03',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/haikyu-vol-41.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        120,
        'Haikyu!!, Vol. 42: Becoming',
        'Haruichi Furudate',
        'Comedy, Coming-of-age, Sports',
        'Hinata is removed from the game with a fever, leaving Karasuno to battle it out with Kamomedai in the final set without their biggest scorer! Distraught at not being able to be there for his teammates, Hinata watches the rest of the game via broadcast. What does he see from the outside of the court? The Spring Tournament arc comes to an end!',
        '2021-01-05',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/haikyu-vol-42.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        120,
        'Haikyu!!, Vol. 43: The Final Boss',
        'Haruichi Furudate',
        'Comedy, Coming-of-age, Sports',
        'After graduating high school, Hinata books it all the way to Brazil to learn how to play beach volleyball and improve his control and strength. While there, his efforts earn him the moniker “Ninja Shoyo,” and one day he’s approached by another player named Heitor, who is desperate to win his next match and keep his sponsors. Will Hinata’s skills be enough to help his new partner?',
        '2021-03-02',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/haikyu-vol-43.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        120,
        'Haikyu!!, Vol. 44: The Greatest Opponent',
        'Haruichi Furudate',
        'Comedy, Coming-of-age, Sports',
        'Hinata and Kageyama finally meet again, this time in the V.League. Even amid the high-level plays between the top-tier Adlers and Black Jackals, Hinata shows off all that he can do and makes big waves on the court! Once again facing Hinata as an opponent, Kageyama watches him with growing excitement as he navigates the court.',
        '2021-05-04',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/haikyu-vol-44.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        120,
        'Haikyu!!, Vol. 45: Challengers',
        'Haruichi Furudate',
        'Comedy, Coming-of-age, Sports',
        'All the players on the court give everything they’ve got to the game. The Black Jackals vs. Adlers match finally comes to a conclusion! Can Hinata dig one of Ushijima’s nastiest spikes? What of his competition with Kageyama?! This monumental masterpiece of a volleyball manga comes thundering to a close!',
        '2021-08-03',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/haikyu-vol-45.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        121,
        'Black Clover, Vol. 1: The Boy''s Vow',
        'Yuuki Tabata',
        'Action, Comedy, Fantasy',
        'Young Asta was born with no magic ability in a world where magic is everything. In order to prove his strength and keep a promise with his friend, Asta dreams of becoming the greatest mage in the land, the Wizard King!',
        '2016-06-07',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/black-clover-vol-1.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        121,
        'Black Clover, Vol. 2: Those Who Protect',
        'Yuuki Tabata',
        'Action, Comedy, Fantasy',
        'On the orders of the Wizard King, Asta and his allies head to a mysterious dungeon to retrieve a powerful relic. When mages from a rival country show up, however, this mission turns into an all-out battle. Can Asta lead his team to the win?',
        '2016-08-02',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/black-clover-vol-2.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        121,
        'Black Clover, Vol. 3: Assembly at the Royal Capital',
        'Yuuki Tabata',
        'Action, Comedy, Fantasy',
        'Asta and his teammates were ready for trouble when they were sent into a magical dungeon full of traps, but going up against the Diamond Kingdom may be too much for them to handle. Even Yuno couldn’t stand up to Mars and his mineral magic—does Asta have a chance...?!',
        '2016-10-04',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/black-clover-vol-3.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        121,
        'Black Clover, Vol. 4: The Crimson Lion King',
        'Yuuki Tabata',
        'Action, Comedy, Fantasy',
        'Complete chaos has broken out as the Clover Kingdom capital comes under attack by a group of mysterious terrorists. Asta and the other Magic Knights join the fight in order to protect the innocent civilians, but what exactly are the terrorists after?',
        '2016-12-06',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/black-clover-vol-4.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        121,
        'Black Clover, Vol. 5: Light',
        'Yuuki Tabata',
        'Action, Comedy, Fantasy',
        'The mysterious terrorist group calling itself the Eye of the Midnight Sun has been repelled from the Clover Kingdom, but the damage done is great. One of the Magic Knight captains has been gravely injured and Asta''s been kidnapped. How will the Wizard King respond...?',
        '2017-02-07',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/black-clover-vol-5.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        121,
        'Black Clover, Vol. 6: The Man Who Cuts Death',
        'Yuuki Tabata',
        'Action, Comedy, Fantasy',
        'Asta’s vacation is anything but rest and relaxation when children start disappearing all around him. But in order to take down the kidnappers, Asta will have to team up with Gauche, a mage who hates his guts!',
        '2017-04-04',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/black-clover-vol-6.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        121,
        'Black Clover, Vol. 7: A Meeting of the Magic Knight Captains',
        'Yuuki Tabata',
        'Action, Comedy, Fantasy',
        'After the battle with the Eye of the Midnight Sun, the Wizard King suspects that there might be a traitor among the Magic Knights. But who is it, and how can Asta help expose the crooked knight?',
        '2017-06-06',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/black-clover-vol-7.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        121,
        'Black Clover, Vol. 8: Despair vs. Hope',
        'Yuuki Tabata',
        'Action, Comedy, Fantasy',
        'As Asta and the Black Bulls continue their search for the magic stone in the Underwater temple, they are blindsided by Vetto of the Eye of the Midnight Sun. Can the rowdy Black Bulls work together to take down this fearsome foe?',
        '2017-08-01',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/black-clover-vol-8.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        121,
        'Black Clover, Vol. 9: The Strongest Squad',
        'Yuuki Tabata',
        'Action, Comedy, Fantasy',
        'With the battle for the water temple finally over, the Black Bulls return home to the Clover Kingdom as heroes. But more trouble is on the horizon as the Diamond Kingdom launches an invasion! Can Yuno and the Golden Dawn repel the invading mages?',
        '2017-11-07',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/black-clover-vol-9.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        121,
        'Black Clover, Vol. 10: Battlefield Decision',
        'Yuuki Tabata',
        'Action, Comedy, Fantasy',
        'With Asta''s arms damaged beyond repair, the other members of the Black Bulls search for ways to cure him. The powerful magic in the Forest of Witches may offer a ray of hope, but what will Asta have to give up in order to receive the cure...?',
        '2018-02-06',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/black-clover-vol-10.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        121,
        'Black Clover, Vol. 11: It''s Nothing',
        'Yuuki Tabata',
        'Action, Comedy, Fantasy',
        'Asta and friends find themselves facing off against both the Diamond Kingdom and the Eye of the Midnight Sun. Can they defeat both forces and save the Forest of Witches? Perhaps an old enemy will help turn the tide of the battle!',
        '2018-05-01',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/black-clover-vol-11.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        121,
        'Black Clover, Vol. 12: The Briar Maiden''s Melancholy',
        'Yuuki Tabata',
        'Action, Comedy, Fantasy',
        'After a successful trip to the Forest of Witches, Asta and friends receive some well-deserved time off. But when the Magic Knights assemble in the capital for a special festival, a new adventure awaits Asta and Yuno!',
        '2018-08-07',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/black-clover-vol-12.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        121,
        'Black Clover, Vol. 13: Royal Knights Selection Exam',
        'Yuuki Tabata',
        'Action, Comedy, Fantasy',
        'In order to form a new powerful team to take down the nefarious Eye of the Midnight Sun, the Clover Kingdom commences the Royal Knights exam. But mages will need to compete as teams and Asta’s been assigned a teammate who seems impossible to work with!',
        '2018-11-06',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/black-clover-vol-13.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        121,
        'Black Clover, Vol. 14: Gold and Black Sparks',
        'Yuuki Tabata',
        'Action, Comedy, Fantasy',
        'Asta and his teammates move on to the second round of the Royal Knights Selection Test, but have they finally met their match? They''ll have to go all-out if they hope to beat teams made up of some of the strongest Magic Knights in the Clover Kingdom!',
        '2019-02-05',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/black-clover-vol-14.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        121,
        'Black Clover, Vol. 15: The Victors',
        'Yuuki Tabata',
        'Action, Comedy, Fantasy',
        'As the Royal Knights selection test enters its final stage, a surprising team is still in contention! Can Asta or Yuno take the crown? And after the test is over, the real battle begins when the members of the Royal Knights are decided! What will be their first mission…?',
        '2019-05-07',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/black-clover-vol-15.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        121,
        'Black Clover, Vol. 16: An End and a Beginning',
        'Yuuki Tabata',
        'Action, Comedy, Fantasy',
        'Asta and Yuno have been selected as members of the Royal Knights and begin their first mission—to storm the base of the Eye of the Midnight Sun! Meanwhile, the Black Bulls’s base is also under attack. Can the remaining members protect their home? And who''s this brand-new guy who can control the base itself?!',
        '2019-07-02',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/black-clover-vol-16.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        121,
        'Black Clover, Vol. 17: Fall, or Save the Kingdom',
        'Yuuki Tabata',
        'Action, Comedy, Fantasy',
        'With the elves having taken control of many of their allies, Asta and the Royal Knights are in big trouble. Can Mereoleona lead the remaining knights to victory? And where exactly does Yuno stand in this battle?!',
        '2019-09-03',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/black-clover-vol-17.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        121,
        'Black Clover, Vol. 18: The Black Bulls Charge!!!',
        'Yuuki Tabata',
        'Action, Comedy, Fantasy',
        'As Magna and Vanessa struggle against Luck, Asta arrives to help out just in the nick of time. Can the three of them return their friend to his old self? Meanwhile, the Black Bulls base is completely destroyed! Good thing they have a member who excels at putting things back together.',
        '2019-11-05',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/black-clover-vol-18.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        121,
        'Black Clover, Vol. 19: Siblings',
        'Yuuki Tabata',
        'Action, Comedy, Fantasy',
        'With Langris and the other elves from the Golden Dawn assembling in the royal palace, it will be up to Yami and Finral to stop them. And as the battle rages on, Noelle will need to get over her trauma if she hopes to protect those who are precious to her!',
        '2020-01-07',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/black-clover-vol-19.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        121,
        'Black Clover, Vol. 20: Why I Lived This Long',
        'Yuuki Tabata',
        'Action, Comedy, Fantasy',
        'The Black Bulls suddenly find themselves trapped in Dorothy''s magical dream world. With Dorothy having complete control over the space, escape seems impossible! Meanwhile, Asta has his hands full against powerful mirror magic wielded by a former ally!',
        '2020-03-03',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/black-clover-vol-20.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        121,
        'Black Clover, Vol. 21: The Truth of 500 Years',
        'Yuuki Tabata',
        'Action, Comedy, Fantasy',
        'With Asta and Yuno now in the Shadow Palace, the time has finally come to settle the grudge with the elves that has lasted hundreds of years. However, when the true dark force behind everything makes his appearance, the entire direction of the battle will shift dramatically!',
        '2020-06-02',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/black-clover-vol-21.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        121,
        'Black Clover, Vol. 22: Dawn',
        'Yuuki Tabata',
        'Action, Comedy, Fantasy',
        'With the help of the first Wizard King and the leader of the elves, Asta and Yuno now might have a chance against the Devil’s unlimited power. But in order to put an end to this long battle, the two young mages will have to show strength that they’ve never shown before!',
        '2020-08-04',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/black-clover-vol-22.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        121,
        'Black Clover, Vol. 23: As Pitch Black as It Gets',
        'Yuuki Tabata',
        'Action, Comedy, Fantasy',
        'With the devil finally defeated, the Magic Knights are working hard to rebuild the damage done to the Clover Kingdom. Unfortunately for Asta, all the blame is being pinned on him and he’s set to be executed. He’s in the most trouble he’s ever been in, but you never count out a Black Bull!',
        '2020-11-03',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/black-clover-vol-23.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        121,
        'Black Clover, Vol. 24: The Beginning of Hope and Despair',
        'Yuuki Tabata',
        'Action, Comedy, Fantasy',
        'After six months of training in the Heart Kingdom, Asta and his fellow magic knights are ready to show off their improvements. Will Asta’s muscles be enough when the devil-powered Spade Kingdom begins their invasion, or will he need some new tricks?',
        '2021-01-05',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/black-clover-vol-24.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        121,
        'Black Clover, Vol. 25: Humans and Evil',
        'Yuuki Tabata',
        'Action, Comedy, Fantasy',
        'The Spade Kingdom’s Dark Triad has launched an all-out attack on the Heart Kingdom and the Black Bulls. While Asta and company have gotten stronger, can they stand up to these new devil-possessed mages? This might be the perfect time for Yami to save the day!',
        '2021-05-04',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/black-clover-vol-25.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        121,
        'Black Clover, Vol. 26: Black Oath',
        'Yuuki Tabata',
        'Action, Comedy, Fantasy',
        'As Noelle and others are training in the Heart Kingdom, Dark Triad member Vanica launches an attack! The Clover magic knights will need to work as a team if they hope to take down Vanica and her devil, Megicula. Can Noelle protect the Heart Kingdom and take down the devil who killed her mother?!',
        '2021-08-03',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/black-clover-vol-26.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        121,
        'Black Clover, Vol. 27: The Devil-Binding Ritual',
        'Yuuki Tabata',
        'Action, Comedy, Fantasy',
        'Asta will need to get much more powerful if he ever hopes to defeat the demonic leaders of the Spade Kingdom. Things look bleak, but then a mysterious mage named Nacht appears—and he knows a few things about harnessing a devil''s power. Does Asta have what it takes to learn how to control his own devil powers and rescue Captain Yami?',
        '2021-11-02',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/black-clover-vol-27.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        121,
        'Black Clover, Vol. 28: The Battle Begins',
        'Yuuki Tabata',
        'Action, Comedy, Fantasy',
        'It’s the Dark Triad vs. the Resistance as the battle for the Spade Kingdom begins! To win it’s going to take the Clover Kingdom’s best—and for Asta and Yuno to surpass their limits like never before!',
        '2022-02-01',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/black-clover-vol-28.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        121,
        'Black Clover, Vol. 29: A Night With No Morning',
        'Yuuki Tabata',
        'Action, Comedy, Fantasy',
        'Having finally mastered Devil Union, Asta must head to the Spade Kingdom to help his friends. But he’s gonna need some help getting there. And will he be ready for the devilish terrors that await him?',
        '2022-06-07',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/black-clover-vol-29.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        121,
        'Black Clover, Vol. 30: Glad Tidings',
        'Yuuki Tabata',
        'Action, Comedy, Fantasy',
        'The battle against the Dark Triad intensifies as Magna and Noelle join the fray. They’ll need to use their most powerful spells to stand a chance against these vicious devil users. But is this fight just a prelude to even greater horrors…?',
        '2022-09-06',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/black-clover-vol-40.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        121,
        'Black Clover, Vol. 31: Unyielding Right and Wrong',
        'Yuuki Tabata',
        'Action, Comedy, Fantasy',
        'Noelle and her family have finally taken revenge against the devil who killed their mother, but they can’t celebrate just yet. One member of the Dark Triad remains, and it’ll be up to Yuno to put an end to this battle once and for all!',
        '2022-12-06',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/black-clover-vol-31.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        121,
        'Black Clover, Vol. 32: Excuses',
        'Yuuki Tabata',
        'Action, Comedy, Fantasy',
        'To save Yami, the Black Bulls storm their way into enemy territory. And with a powered-up Asta joining the fight, the battle may be going their way. But when the most powerful devil in the underworld finally makes his appeareance, the entire world may be on the verge of destruction!',
        '2023-03-07',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/black-clover-vol-32.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        121,
        'Black Clover, Vol. 33: Final Declaration',
        'Yuuki Tabata',
        'Action, Comedy, Fantasy',
        'In the battle for humanity, Yami, Nacht, and Yuno give it their all against the king of devils, but it may not be enough. It’ll be up to Asta and Leibe to surpass their limits together and finally avenge their mother!',
        '2023-11-07',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/black-clover-vol-33.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        121,
        'Black Clover, Vol. 34: Watch the Night',
        'Yuuki Tabata',
        'Action, Comedy, Fantasy',
        'As the Clover Kingdom reacts to the news of Asta’s apparent death, the young magicless knight awakens in the mysterious Land of the Sun. Can he survive the hard training there and gain a new power that can challenge Lucius?',
        '2024-03-04',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/black-clover-vol-34.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        121,
        'Black Clover, Vol. 35: Well Done',
        'Yuuki Tabata',
        'Action, Comedy, Fantasy',
        'With Ichika and the others in trouble, Asta arrives to save the day. Has he mastered his new Zetten technique, and will it work against Lucius’s Paladins? Meanwhile, Lucius launches his final attack on the Clover Kingdom. Can the Magic Knights prevent the end of the world?',
        '2024-07-07',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/black-clover-vol-35.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        122,
        'Dr. STONE, Vol. 1: Stone World',
        'Riichiro Inagaki',
        'Action, Comedy, Science Fiction',
        'One fateful day, all of humanity was petrified by a blinding flash of light. After several millennia, high schooler Taiju awakens and finds himself lost in a world of statues. However, he’s not alone! His science-loving friend Senku’s been up and running for a few months and he''s got a grand plan in mind—to kickstart civilization with the power of science!',
        '2018-09-04',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/dr-stone-vol-1.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        122,
        'Dr. STONE, Vol. 2: Two Kingdoms of the Stone World',
        'Riichiro Inagaki',
        'Action, Comedy, Science Fiction',
        'Senku, Taiju and Yuzuriha are well on their way to crafting gunpowder when they spot smoke far off in the distance. Convinced that it’s a sign of other humans, Senku takes a huge risk by sending up a smoke signal of their own. Meanwhile, Tsukasa is determined to stop their progress on gunpowder, and his arrival on the scene could spell the end for our heroes!',
        '2018-11-06',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/dr-stone-vol-2.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        122,
        'Dr. STONE, Vol. 3: Where Two Million Years Have Gone',
        'Riichiro Inagaki',
        'Action, Comedy, Science Fiction',
        'Upon arriving at a primitive village, science fanatic Senku schemes to recruit the villagers to help him bring about a new civilization based on science! His first target is a young, inquisitive villager named Chrome, whom Senku wins over by defeating him in a battle of wits. Their first big task? To find a cure for Kohaku''s older sister and the village shamaness—Ruri!',
        '2019-01-01',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/dr-stone-vol-3.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        122,
        'Dr. STONE, Vol. 4: Senku''s Lab',
        'Riichiro Inagaki',
        'Action, Comedy, Science Fiction',
        'Senku and friends continue their quest to procure a sulfa drug panacea for Ruri, the village shamaness who is gravely ill! The toughest ingredient to obtain is sulfuric acid, the search for which will lead them on a death-defying journey! Meanwhile, the Grand Bout Martial Arts Tournament approaches, with the chief''s throne offered as a prize to the winner!',
        '2019-03-05',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/dr-stone-vol-4.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        122,
        'Dr. STONE, Vol. 5: Tale for the Ages',
        'Riichiro Inagaki',
        'Action, Comedy, Science Fiction',
        'The Grand Bout Tournament to decide the village chief has begun! Standing in the way of Senku’s Kingdom of Science is the powerful warrior Magma, who''s facing Kinro in the opening match. Kinro''s bad eyesight gives him a decided disadvantage, but thanks to the power of science, a pair of glasses might just be the thing to tip the scales in his favor!',
        '2019-05-07',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/dr-stone-vol-5.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        122,
        'Dr. STONE, Vol. 6: Stone Wars',
        'Riichiro Inagaki',
        'Action, Comedy, Science Fiction',
        'Senku’s father, the astronaut Byakuya, returned to Earth shortly after humanity turned to stone. What did he leave behind for his son to discover thousands of years later?
		In the meantime, Senku and the villagers have to contend with attackers from the Tsukasa Empire. The dire situation calls for drastic measures, so they start work on their strongest weapon yet...',
        '2019-07-02',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/dr-stone-vol-6.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        122,
        'Dr. STONE, Vol. 7: Voices From Here To Eternity',
        'Riichiro Inagaki',
        'Action, Comedy, Science Fiction',
        'Senku, Chrome and Magma go spelunking for a rare mineral, but can they survive the dangers of a real-life treasure dungeon and make it back alive? They have no choice if they want to create the greatest “weapon” of modern times—the cell phone!',
        '2019-09-03',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/dr-stone-vol-7.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        122,
        'Dr. STONE, Vol. 8: Hotline',
        'Riichiro Inagaki',
        'Action, Comedy, Science Fiction',
        'In order to win the coming battle without shedding any blood, Senku and friends decide to infiltrate the Tsukasa Empire and install a secret hotline! But who will answer the first crucial phone call?! Meanwhile, the Kingdom of Science is hard at work on a steam engine for their motor vehicle! It’s time to bring the industrial revolution to the stone world!',
        '2019-11-05',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/dr-stone-vol-8.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        122,
        'Dr. STONE, Vol. 9: Final Battle',
        'Riichiro Inagaki',
        'Action, Comedy, Science Fiction',
        'It’s the final showdown between the Kingdom of Science and the Tsukasa Empire! Senku and his allies are ready to steal back the miracle cave, but the entire operation hinges on the first 20 seconds of battle! Which will lead humanity into the future—science or strength? The fateful countdown starts now!',
        '2020-01-07',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/dr-stone-vol-9.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        122,
        'Dr. STONE, Vol. 10: Wings of Humanity',
        'Riichiro Inagaki',
        'Action, Comedy, Science Fiction',
        'In light of Hyoga''s betrayal, Senku and Tsukasa vow to fight together, forming the ultimate tag team! Then, Senku and friends are breezing through more technological advancements in order to solve the mystery behind the petrification, but their impending voyage on the high seas will require a ship and a captain! It''s time to relive the age of exploration!',
        '2020-03-03',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/dr-stone-vol-10.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        122,
        'Dr. STONE, Vol. 11: First Contact',
        'Riichiro Inagaki',
        'Action, Comedy, Science Fiction',
        'The advent of the hot-air balloon means Senku and friends can start making accurate maps. And with more allies than ever, the Kingdom of Science starts a food revolution to create tasty, long-lasting bread to feed everyone in the kingdom. Then, while testing their new motorboat in nearby waters, they intercept a cryptic message. Could there be others who survived the petrification?!',
        '2020-05-05',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/dr-stone-vol-11.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        122,
        'Dr. STONE, Vol. 12: The Secret Of Petrification',
        'Riichiro Inagaki',
        'Action, Comedy, Science Fiction',
        'The Kingdom of Science is now in uncharted waters! Motivated to find out the meaning behind the cryptic message they intercepted, Senku and a select few prepare for a long overseas voyage. What they find on the first stop on their journey might provide a clue to the mysterious petrification that ended civilization!',
        '2020-07-07',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/dr-stone-vol-12.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        122,
        'Dr. STONE, Vol. 13: Science Wars',
        'Riichiro Inagaki',
        'Action, Comedy, Science Fiction',
        'Kohaku plans to fool the island''s ruler in order to infiltrate his harem and steal the petrification weapon, but first Senku needs to retrieve the mobile lab to give Kohaku a total scientific makeover. However, the island’s fiercest warriors have taken over their ship, so the Kingdom of Science might need a little help to pull off this heist!',
        '2020-09-01',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/dr-stone-vol-13.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        122,
        'Dr. STONE, Vol. 14: Medusa''s True Face',
        'Riichiro Inagaki',
        'Action, Comedy, Science Fiction',
        'With a machine capable of producing unlimited revival fluid almost completed, Senku and friends will be ready to strike back against the Petrification Kingdom! But first they have to rescue their petrified friends! A drone would also come in handy, which means reviving the Kingdom of Science’s godly artisan, Kaseki! But before that, they’ll need to bring someone else back…',
        '2020-11-03',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/dr-stone-vol-14.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        122,
        'Dr. STONE, Vol. 15: The Strongest Weapon is...',
        'Riichiro Inagaki',
        'Action, Comedy, Science Fiction',
        'While the Kingdom of Science is busy reviving people, Senku’s task force is putting together a plan to nab the petrification device. Once the equipment’s ready, it’ll be a three-way showdown between the Kingdom of Science, the Petrification Kingdom and the mighty warrior Moz! But Senku’s enemies are one step ahead with a scheme of their own…',
        '2021-02-02',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/dr-stone-vol-15.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        122,
        'Dr. STONE, Vol. 16: Medusa vs. Science',
        'Riichiro Inagaki',
        'Action, Comedy, Science Fiction',
        'The battle between the Kingdom of Science and Petrification Kingdom is down to a mano a mano match between Senku and Ibara! With his petrified friends’ spirits supporting him, can Senku finally get his hands on the all-powerful petrification weapon?! Later, a shocking revelation about the mysterious “Why-Man” leads the Kingdom of Science on a new adventure!',
        '2021-04-06',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/dr-stone-vol-16.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        122,
        'Dr. STONE, Vol. 17: Pioneers of Earth',
        'Riichiro Inagaki',
        'Action, Comedy, Science Fiction',
        'The Kingdom of Science is off on a high-seas voyage to the U.S.A. However, Senku and Ryusui are soon divided on how best to chart their course, leading to all-out war—in the form of a poker game! After the winner is determined, what awaits their crew on the large continent to the east?!',
        '2021-07-06',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/dr-stone-vol-17.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        122,
        'Dr. STONE, Vol. 18: Science is Elegant',
        'Riichiro Inagaki',
        'Action, Comedy, Science Fiction',
        'It’s the Kingdom of Science versus the Kingdom of Science! This showdown between Senku and Dr. Xeno is a race to see which side can take down the enemy’s science leader first! Despite the revelation of Dr. Xeno’s unexpected history and connection with Senku, Stanley’s deadly sniper rifle is already aimed right at the Perseus!',
        '2021-09-07',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/dr-stone-vol-18.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        122,
        'Dr. STONE, Vol. 19: Corn City: Population One Million',
        'Riichiro Inagaki',
        'Action, Comedy, Science Fiction',
        'Hoping to capture Dr. Xeno, the Kingdom Science is hard at work formulating strategies. Meanwhile, the enemy is working on a secret weapon of their own! The impending science battle will be a heart-pounding fight for supremacy on land, sea, and air!',
        '2021-11-02',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/dr-stone-vol-19.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        122,
        'Dr. STONE, Vol. 20: Medusa Mechanism',
        'Riichiro Inagaki',
        'Action, Comedy, Science Fiction',
        'Senku and Dr. Xeno are the Stone World’s top two scientists, and now they’re teaming up in search of the origin of the petri-beam that zapped all of humanity. But the road to where it all started is proving to be a bumpy one! Can the crew traverse nature to make it deep into South America, all while dodging the ferociously dogged Stanley?',
        '2022-02-01',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/dr-stone-vol-20.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        122,
        'Dr. STONE, Vol. 21: Stone Sanctuary',
        'Riichiro Inagaki',
        'Action, Comedy, Science Fiction',
        'The race across South America is on as the team dives into the Amazon rain forest, hoping to reach the source of petrification. When they arrive, Senku and friends discover a scene that’s so full of malice it’s sickening! Deeper into the Amazon—at the so-called Stone Sanctuary—the final battle against Stanley draws near!',
        '2022-05-03',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/dr-stone-vol-21.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        122,
        'Dr. STONE, Vol. 22: Our Stone World',
        'Riichiro Inagaki',
        'Action, Comedy, Science Fiction',
        'It’s the final showdown against the unrelenting Stanley! The Kingdom of Science is losing the fight, but they do have one desperate strategy left—they plan to activate the Medusa device! As their casualties mount, will Senku and friends entrust their fate to the mechanism’s ominous light?!',
        '2022-07-05',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/dr-stone-vol-22.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        122,
        'Dr. STONE, Vol. 23: Future Engine',
        'Riichiro Inagaki',
        'Action, Comedy, Science Fiction',
        'Senku is back in action, and his revival leads to the Kingdom of Science’s triumphant return. However, the process has revealed a startling secret about the petrification phenomenon—one that represents a forbidden fruit for humanity! Meanwhile, the mission to reach the moon is ramping up into a project of global scale!',
        '2022-10-04',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/dr-stone-vol-23.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        122,
        'Dr. STONE, Vol. 24: Stone to Space',
        'Riichiro Inagaki',
        'Action, Comedy, Science Fiction',
        'Senku and company are determined to reach the moon, but first they face their greatest obstacle yet—building a computer! They need the help of a genius programmer named Sai, who just happens to be Ryusui’s older brother. As progress on the rocket continues, Senku shocks the Kingdom of Science when he reveals a grim truth about their mission…',
        '2023-01-03',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/dr-stone-vol-24.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        122,
        'Dr. STONE, Vol. 25: 0',
        'Riichiro Inagaki',
        'Action, Comedy, Science Fiction',
        'Hoping to get a lock on Why-Man’s position, the Kingdom of Science builds an imaging satellite. Despite repeated failures launching their rocket, Senku and Xeno are determined to make it succeed! Meanwhile, Chrome and Suika are hard at work on their secret project to ensure the safe return of everyone on the moon mission.',
        '2023-04-04',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/dr-stone-vol-25.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        122,
        'Dr. STONE, Vol. 26: A Future To Get Excited About',
        'Riichiro Inagaki',
        'Action, Comedy, Science Fiction',
        'Senku has reached that final frontier his own father once traversed—outer space! Unfortunately, the moon mission runs into a sudden, unexpected crisis. Who or what is Why-Man’s true identity? And what fate awaits humanity? The science-powered adventure comes to its dramatic conclusion!',
        '2023-07-04',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/dr-stone-vol-26.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        123,
        'Blue Lock, Vol. 1',
        'Muneyuki Kaneshiro',
        'Action, Drama, Sports',
        'After a disastrous defeat at the 2018 World Cup, Japan''s team struggles to regroup. But what''s mising? An absolute ace striker. The Football Union is hell-bent on creating a striker who hungers for goals and thirsts for victory, so Blue Lock -- a rigorous training ground for 300 of Japan''s best and brightest youth players -- is created. To survive this battle royale, the last striker standing will have to out-muscle and out-ego everyone who stands in his way!',
        '2021-03-16',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/blue-lock-vol-1.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        123,
        'Blue Lock, Vol. 2',
        'Muneyuki Kaneshiro',
        'Action, Drama, Sports',
        'Yoichi Isagi, one of three hundred high school soccer players is in Team Z--the lowest ranked group in the controversial training facility, Blue Lock, where the aim is to create Japan''s best striker. To survive their first round-robin tournament, Isagi''s Team Z will need to find a way to use their unique "weapons," while struggling through a clash of egos. But Isagi grapples to understand what his strength is as a striker...',
        '2021-04-20',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/blue-lock-vol-2.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        123,
        'Blue Lock, Vol. 3',
        'Muneyuki Kaneshiro',
        'Action, Drama, Sports',
        'Savoring the sweet taste of victory against Team Y, Team Z is pumped to face their next opponent in the first selection round-robin tournament--Team W! But cracks begin to show within the shaky bonds of Team Z, and internal fears freeze players in their tracks on the field. In the face of Team W''s powerful aces, the Wanima twins, will Team Z be able to come together in time to escape defeat?',
        '2021-05-18',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/blue-lock-vol-3.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        123,
        'Blue Lock, Vol. 4',
        'Muneyuki Kaneshiro',
        'Action, Drama, Sports',
        'It''s the final round of the first selection and Team Z needs to win against Team V--the undefeated team of Wing 5--to survive! A triple threat awaits Isagi, including prodigy Seishiro Nagi, who only started playing soccer six months ago. Moreover, Team Z is still one man down after Kuon''s brutal betrayal in the previous game. The odds are stacked against them as they enter the pitch, and Isagi and his teammates are becoming painfully aware of how weak they really are. In this end, is it all pointless? Or will desperation triumph over talent?',
        '2021-06-15',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/blue-lock-vol-4.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        123,
        'Blue Lock, Vol. 5',
        'Muneyuki Kaneshiro',
        'Action, Drama, Sports',
        'In the face of Team V, Team Z has managed to catch up 3-3 with fifteen minutes remaining. Amid this tense environment, all the players seek their "awakening" that will take their skills to the next level... Will they manage to beat Team V and qualify for the next selection--or will they be stuck on the playing field with nowhere to go?',
        '2021-07-20',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/blue-lock-vol-5.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        123,
        'Blue Lock, Vol. 6',
        'Muneyuki Kaneshiro',
        'Action, Drama, Sports',
        'After Isagi and the rest of Team Z clear the first selection round, they split up to face the second selection individually. Waiting beyond the first door is Blue Lock Man, a cutting-edge goalkeeping AI system. A new group of incredible strikers and shocking rules await Isagi in the second selection round...!!',
        '2021-08-17',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/blue-lock-vol-6.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        123,
        'Blue Lock, Vol. 7',
        'Muneyuki Kaneshiro',
        'Action, Drama, Sports',
        'In the second selection''s rival battles -- where the winners can choose one player from the losing team -- Isagi and Nagi have just lost Bachira to Rin Itoshi and the other top strikers. Now they must prove the strength of their individual abilities in a fight against Shouei Barou, the top scoring player in Wing 5. If they lose, they''ll be at risk of disqualification... As Isagi takes the fight to King Barou, he''s aiming to end up on the side of the prodigies!',
        '2021-09-21',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/blue-lock-vol-7.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        123,
        'Blue Lock, Vol. 8',
        'Muneyuki Kaneshiro',
        'Action, Drama, Sports',
        'The newly formed team of Isagi, Nagi, and Barou head to their next rival battle, where they face Kunigami, Chigiri, and Reo. Isagi knows their victory will depend on the team''s ability to form a "chemical reaction" with their play styles. Isagi and Nagi have a fluid synergy, but Barou seems to be chafing against his new teammates... Who will emerge victorious from the battle of egos?!',
        '2021-10-19',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/blue-lock-vol-8.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        123,
        'Blue Lock, Vol. 9',
        'Muneyuki Kaneshiro',
        'Action, Drama, Sports',
        'Thanks to Barou''s awakening, Isagi''s team manages to defeat the trio of Kunigami, Chigiri, and Reo. And the one that Isagi chooses to steal is... The new four-man team sets out for a rematch against the Top Three and Bachira. Will the "monster" that fuels Isagi''s ego be enough to take down the prodigy striker Rin Itoshi?!',
        '2021-11-16',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/blue-lock-vol-9.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        123,
        'Blue Lock, Vol. 10',
        'Muneyuki Kaneshiro',
        'Action, Drama, Sports',
        'The rematch against the Top Three requires all the players to use their "weapons" to the fullest. Isagi has made it his goal to defeat Rin Itoshi and steal back Bachira, but he once again finds himself outclassed by Rin in every area. Can Isagi find a way to devour Rin? And what does Bachira''s "monster" have to say about all this?!',
        '2021-12-21',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/blue-lock-vol-10.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        123,
        'Blue Lock, Vol. 11',
        'Muneyuki Kaneshiro',
        'Action, Drama, Sports',
        'With seconds left on the clock, Isagi manages to weave a masterful play—until Rin Itoshi and what seems like a stroke of bad luck deal the definitive blow. But what role does luck really play in a soccer match? Ego is eager to impart his wisdom on the advancing players, with the unknowns of the Third Selection looming just ahead…',
        '2022-01-18',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/blue-lock-vol-11.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        123,
        'Blue Lock, Vol. 12',
        'Muneyuki Kaneshiro',
        'Action, Drama, Sports',
        'After making it through the grueling Second Selection, Isagi and the remaining thirty-four strikers prepare for their next challenge, a match against the current U-20 Japan team. At stake: a chance to represent Japan on the world stage as part of the U-20 team. However, with only eleven spots available on the Blue Lock team, Isagi must first clear tryouts if he is to keep his dreams alive. Can he assert his place among the best of the best?!',
        '2022-03-15',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/blue-lock-vol-12.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        123,
        'Blue Lock, Vol. 13',
        'Muneyuki Kaneshiro',
        'Action, Drama, Sports',
        'Thanks to a last-minute goal, Isagi manages to prove his worth and earn his teammates’ respect in the first match of tryouts. But more matches remain, and Isagi will need to master his new “reflexive thinking” ability to earn a place on the Blue Lock Eleven. The board is almost set... Prepare for the ultimate contest between the Blue Lock strikers’ “egoism” and the U-20 Japan team’s legendary defense!',
        '2022-05-17',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/blue-lock-vol-13.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        123,
        'Blue Lock, Vol. 14',
        'Muneyuki Kaneshiro',
        'Action, Drama, Sports',
        'The curtain finally rises on the Blue Lock Eleven versus U-20 Japan game. Deprived of their wild-card striker, Shidou, the Blue Lock Eleven must find a way to break through the ironclad defense of the so-called "diamond generation." Individual battles play out across the field as the Itoshi brothers revisit old rivalries and Isagi goes head-to-head with a fellow "reflexive thinker" on the opposing team...',
        '2022-07-19',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/blue-lock-vol-14.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        123,
        'Blue Lock, Vol. 15',
        'Muneyuki Kaneshiro',
        'Action, Drama, Sports',
        'Thanks to Rin Itoshi’s screamer and some solid defending in the dying minutes of the first half, the Blue Lock Eleven are up 2-1 against the U-20 Japan team. Morale is running low in the U-20 locker room, and things only get worse when Sae Itoshi threatens to leave. Just then, an ominous figure emerges from the wings... The demon striker Ryusei Shidou is finally loose and ready to run rampant!',
        '2022-09-20',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/blue-lock-vol-15.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        123,
        'Blue Lock, Vol. 16',
        'Muneyuki Kaneshiro',
        'Action, Drama, Sports',
        'Thanks to Ryusei Shidou’s explosive entrance, the U-20 Japan team has seized the initiative in the second half. Just when things are looking dire for the Blue Lock Eleven, Ego produces his trump card, Shouei Barou. “King Barou” proceeds to rampage across the field, consuming friend and foe alike, but Rin and Isagi won’t settle for supporting roles. Let the clash of leading actors begin!',
        '2022-11-15',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/blue-lock-vol-16.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        123,
        'Blue Lock, Vol. 17',
        'Muneyuki Kaneshiro',
        'Action, Drama, Sports',
        'The unbelievable match between Blue Lock and Japan''s U-20 team has astonished the audience as the players continue to exceed their own limits. As the rivalry between the Itoshi brothers grows ever deeper, Isagi, Nagi, Bachira, and the rest of the team continue to go after their own goals.',
        '2023-01-17',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/blue-lock-vol-17.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        123,
        'Blue Lock, Vol. 18',
        'Muneyuki Kaneshiro',
        'Action, Drama, Sports',
        'After a disastrous defeat at the 2018 World Cup, Japan''s team struggles to regroup. But what''s missing? An absolute Ace Striker, who can guide them to the win. The Japan Football Union is hell-bent on creating a striker who hungers for goals and thirsts for victory, and who can be the decisive instrument in turning around a losing match...and to do so, they''ve gathered 300 of Japan''s best and brightest youth players. Who will emerge to lead the team...and will they be able to out-muscle and out-ego everyone who stands in their way?',
        '2023-01-17',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/blue-lock-vol-18.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        123,
        'Blue Lock, Vol. 19',
        'Muneyuki Kaneshiro',
        'Action, Drama, Sports',
        'After a disastrous defeat at the 2018 World Cup, Japan’s team struggles to regroup. But what’s missing? An absolute Ace Striker, who can guide them to the win. The Japan Football Union is hell-bent on creating a striker who hungers for goals and thirsts for victory, and who can be the decisive instrument in turning around a losing match…and to do so, they’ve gathered 300 of Japan’s best and brightest youth players. Who will emerge to lead the team…and will they be able to out-muscle and out-ego everyone who stands in their way?',
        '2023-05-16',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/blue-lock-vol-19.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        123,
        'Blue Lock, Vol. 20',
        'Muneyuki Kaneshiro',
        'Action, Drama, Sports',
        'After a disastrous defeat at the 2018 World Cup, Japan’s team struggles to regroup. But what’s missing? An absolute Ace Striker, who can guide them to the win. The Japan Football Union is hell-bent on creating a striker who hungers for goals and thirsts for victory, and who can be the decisive instrument in turning around a losing match…and to do so, they’ve gathered 300 of Japan’s best and brightest youth players. Who will emerge to lead the team…and will they be able to out-muscle and out-ego everyone who stands in their way?',
        '2023-07-18',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/blue-lock-vol-20.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        123,
        'Blue Lock, Vol. 21',
        'Muneyuki Kaneshiro',
        'Action, Drama, Sports',
        'After a disastrous defeat at the 2018 World Cup, Japan’s team struggles to regroup. But what’s missing? An absolute Ace Striker, who can guide them to the win. The Japan Football Union is hell-bent on creating a striker who hungers for goals and thirsts for victory, and who can be the decisive instrument in turning around a losing match...and to do so, they’ve gathered 300 of Japan’s best and brightest youth players. Who will emerge to lead the team...and will they be able to out-muscle and out-ego everyone who stands in their way?',
        '2023-09-05',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/blue-lock-vol-21.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        123,
        'Blue Lock, Vol. 22',
        'Muneyuki Kaneshiro',
        'Action, Drama, Sports',
        'After a disastrous defeat at the 2018 World Cup, Japan’s team struggles to regroup. But what’s missing? An absolute Ace Striker, who can guide them to the win. The Japan Football Union is hell-bent on creating a striker who hungers for goals and thirsts for victory, and who can be the decisive instrument in turning around a losing match…and to do so, they’ve gathered 300 of Japan’s best and brightest youth players. Who will emerge to lead the team…and will they be able to out-muscle and out-ego everyone who stands in their way?',
        '2023-11-07',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/blue-lock-vol-22.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        123,
        'Blue Lock, Vol. 23',
        'Muneyuki Kaneshiro',
        'Action, Drama, Sports',
        'With a tied score, the third match of the Neo Egotist League, Germany vs. England, enters its endgame! Isagi sees through Chris’s decisive play and manages to set up a counterattack. But Yukimiya, determined not to lose to his fate, swoops in to steal the spotlight! As logic and idealism face off, Isagi tries to find a new way of thinking to defeat Kaiser… Can he awaken in a way nobody else could predict? And when the dust settles, who will emerge as the hero?!',
        '2024-01-02',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/blue-lock-vol-23.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        123,
        'Blue Lock, Vol. 24',
        'Muneyuki Kaneshiro',
        'Action, Drama, Sports',
        'Germany has defeated England thanks to Isagi and Yukimiya’s coordinated goal. Determined to score his own goal next time and defeat Kaiser, Isagi throws himself into special training to find a “100%” certain scoring method. Meanwhile, Hiori is lamenting the fact that he’s yet to make an appearance on the field. What’s the past he’s concealed in his heart, and how does he really feel about soccer…? As Germany prepares to face Shouei Barou and the Italian team, which eleven players will stand on the field?!',
        '2024-03-05',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/blue-lock-vol-24.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        124,
        'Kagurabachi, Vol. 1: Mission',
        'Takeru Hokazono',
        'Action, Drama, Supernatural',
        'Chihiro Rokuhira''s father, Kunishige, is the most famous swordsmith in the land. Thanks to his six enchanted blades, the war that has been gripping the nation ends and peaceful days follow. After the war, he retrieves all six blades and hides them in the cellar of his workshop—but sorcerers raid his home and leave Kunishige dead in front of Chihiro. Many years later, Chihiro wields Kunishige’s seventh and final enchanted blade on a mission to retrieve the stolen swords!',
        '2024-11-05',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/kagurabachi-vol-1.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        125,
        'Slam Dunk, Vol. 1',
        'Takehiko Inoue',
        'Comedy, Coming-of-age, Sports',
        'Takehiko Inoue''s legendary beloved basketball manga is finally here and the tale of a lifetime is in your hands.
		Hanamichi Sakuragi''s got no game with girls--none at all! It doesn''t help that he''s known for throwing down at a moment''s notice and always coming out on top. A hopeless bruiser, he''s been rejected by 50 girls in a row! All that changes when he meets the girl of his dreams, Haruko, and she''s actually not afraid of him! When she introduces him to the game of basketball, his life is changed forever...',
        '2008-09-02',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/slam-dunk-vol-1.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        125,
        'Slam Dunk, Vol. 2',
        'Takehiko Inoue',
        'Comedy, Coming-of-age, Sports',
        'He may be a pain in the butt, but Hanamichi''s athletic prowess and monstrous strength have not gone unnoticed by the captain of Shohoku''s judo team. Hoping to take his troupe to a national title, the judo captain is willing to go to great lengths to lure Hanamichi away from the court and get him on the sparring mat. Will out-and-out bribery convince Hanamichi that judo''s the way to go, or will he stay a basketball man to the very end?',
        '2009-02-03',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/slam-dunk-vol-2.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        125,
        'Slam Dunk, Vol. 3',
        'Takehiko Inoue',
        'Comedy, Coming-of-age, Sports',
        'For a self-proclaimed genius such as Sakuragi, executing a dazzling slam dunk is no problem at all, but what about some other basketball moves that require a bit more finesse? With the help of Haruka (and some goading from captain Akagi), Sakuragi attempts to put his pride in check and learn how to pull off a basic layup. In theory it should be easy...but sometimes the simplest shots are the toughest to master.',
        '2009-04-07',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/slam-dunk-vol-3.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        125,
        'Slam Dunk, Vol. 4',
        'Takehiko Inoue',
        'Comedy, Coming-of-age, Sports',
        'Shohoku''s (somewhat) friendly game against Ryonan finally gets underway. Old rivalries reignite with captain Akagi going toe-to-toe with Ryonan''s center, Uozumi. Hanamichi has flat-out declared that he will personally shut down Ryonan''s ace, Sendoh, but will Kaede Rukawa take care of things before Hanamichi even gets a chance to hit the floor? Either way, this is bound to be a game to remember.',
        '2009-06-02',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/slam-dunk-vol-4.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        125,
        'Slam Dunk, Vol. 5',
        'Takehiko Inoue',
        'Comedy, Coming-of-age, Sports',
        'Hanamichi finally gets some game time as a substitute for the slightly injured captain Akagi and quickly goes about making a spectacle of himself. Not only does he manage to strip the ball from Ryonan''s veteran center, but he also succeeds in making several key passes that result in some much-needed baskets. With Shohoku closing in on their opponents'' lead, is Hanamichi on the verge of proving that he has what it takes to become the next captain?',
        '2009-08-04',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/slam-dunk-vol-5.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        125,
        'Slam Dunk, Vol. 6',
        'Takehiko Inoue',
        'Comedy, Coming-of-age, Sports',
        'With just a minute remaining on the game clock, Shohoku still trails Ryonan by four points. Hoping to put this match away for good, Ryonan hands the ball to their ace Sendoh, but they make the fatal error of overlooking the incredibly erratic (and at times phenomenally talented) Hanamichi. With a shot block that sets up a clinching basket for superstar Kaede Rukawa, Shohoku still has a chance for the win, but have they already chewed up too much time in the process?',
        '2009-10-06',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/slam-dunk-vol-6.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        125,
        'Slam Dunk, Vol. 7',
        'Takehiko Inoue',
        'Comedy, Coming-of-age, Sports',
        'Though they initially got off to a rocky start, Hanamichi and Ryota Miyagi quickly form a bond based on their mutual experiences with heartbreak (and being all-around losers when it comes to the ladies). Their unlikely camaraderie also helps in firing up the rest of the Shohoku team and gives everyone a substantial morale boost. This all comes to an abrupt halt, though, when a group of thugs with a score to settle with Ryota crash a practice session. Explosive personalities collide as everyone in attendance braces themselves for an all-out brawl!',
        '2009-12-01',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/slam-dunk-vol-7.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        125,
        'Slam Dunk, Vol. 8',
        'Takehiko Inoue',
        'Comedy, Coming-of-age, Sports',
        'The fists continue to fly as Hanamichi and Ryota refuse to back down from their full-court rumble with a group of angry thugs. Luckily, the fight comes to an abrupt halt when Kogure--one of the more sensible members of the Shohoku squad--begins reminiscing about one of the combatants. He may be a punk now, but a little while ago, Hisashi Mitsui was a star player with almost limitless potential. Though a nasty injury cut his ambitions short, is Mitsui truly ready to give up on basketball forever?',
        '2010-02-02',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/slam-dunk-vol-8.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        125,
        'Slam Dunk, Vol. 9',
        'Takehiko Inoue',
        'Comedy, Coming-of-age, Sports',
        'As luck would have it, the basketball team narrowly avoids suspension over the all-out-brawl incident when Yohei and Mitsui''s friends take responsibility. Now, with Mitsui back in the lineup for the first time in two years, Shohoku quickly resumes practice in preparation for their upcoming tournament. As punishment for the lack of discipline they displayed in the fight, though, Coach Anzai decides on a starting lineup for Shohoku''s game without Hanamichi, Rukawa, Ryota and Mitsui. Can Anzai''s squad hold their own when their best players (and perpetual problem children) ride the bench?',
        '2010-04-06',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/slam-dunk-vol-9.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        125,
        'Slam Dunk, Vol. 10',
        'Takehiko Inoue',
        'Comedy, Coming-of-age, Sports',
        'Shohoku advances to the final four in their prefecture, but the team they will face next, Shoyo, boasts one of the tallest squads around. Hoping to capitalize on his uncanny rebounding skills, Coach Anzai places Sakuragi in the starting five, but the Shohoku boys struggle against their opponents'' marked height advantage. Miyagi''s speed and Rukawa''s finesse help their team chip away at Shoyo''s lead, but with Akagi being outplayed at center, a Shohoku victory is looking less likely by the minute.',
        '2010-06-01',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/slam-dunk-vol-10.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        125,
        'Slam Dunk, Vol. 11',
        'Takehiko Inoue',
        'Comedy, Coming-of-age, Sports',
        'Shoyo''s ace, Fujima, drops himself into the lineup and quickly helps his team retake the lead from Shohoku, and despite struggling with fatigue, Mitsui stays on the floor as well. Realizing that they are the keys to winning the game, Coach Anzai focuses on both Mitsui''s scoring finesse and Hanamichi''s monstrous rebounding, but with only five minutes left on the game clock, Shohoku will need to deliver, and fast. Which player will ignite the spark that will carry Shohoku on to victory? And does Mitsui have enough stamina left to hit some crucial three-pointers?',
        '2010-08-03',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/slam-dunk-vol-11.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        125,
        'Slam Dunk, Vol. 12',
        'Takehiko Inoue',
        'Comedy, Coming-of-age, Sports',
        'The final four teams that will play in the round-robin tournament have been decided, and Shohoku''s one of them. However, Shohoku''s next opponent is Kainan, and they''re known as the "Kings" for good reason--they''ve made it to Nationals sixteen years in a row. Ever since he joined Shohoku, Akagi has dreamed of playing Kainan. His wish is about to come true, but is it one he''ll soon be regretting?',
        '2010-10-05',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/slam-dunk-vol-12.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        125,
        'Slam Dunk, Vol. 13',
        'Takehiko Inoue',
        'Comedy, Coming-of-age, Sports',
        'Shohoku is down fifteen points against the Kings from Kainan, so whom do they turn to in an effort to get back in the black? Superstar Kaede Rukawa, of course. Rukawa''s natural abilities help put some crucial points on the board, and a comeback seems possible, but when Captain Akagi twists his ankle on an opposing player''s foot, Shohoku quickly finds itself without one of its biggest offensive and defensive forces. Can Sakuragi step into Akagi''s shoes and keep Kainan from running away with the game?',
        '2010-12-07',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/slam-dunk-vol-13.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        125,
        'Slam Dunk, Vol. 14',
        'Takehiko Inoue',
        'Comedy, Coming-of-age, Sports',
        'Captain Akagi returns to the game as the second half gets underway, and despite playing on a potentially career-ending sprained ankle, he refuses to let Kainan intimidate him. However, the Kings continue to show Shohoku no mercy, with their star rookie Maki relentlessly attacking the basket and drawing fouls and the ever-reliable Jin widening the lead. As the game clock hits the ten-minute mark, Coach Anzai decides to make a drastic move!',
        '2011-02-01',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/slam-dunk-vol-14.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        125,
        'Slam Dunk, Vol. 15',
        'Takehiko Inoue',
        'Comedy, Coming-of-age, Sports',
        'The Kings from Kainan hold firm to their four-point lead over the boys from Shohoku, and there are only 30 seconds left on the game clock! Mitsui puts up a desperate prayer of a three-pointer, but it''s the always-unpredictable Sakuragi who succeeds in shrinking the point deficit and drawing a crucial foul. But if Sakuragi wants to keep his team''s hope alive, he needs to nail his next free throw...and he''s absolutely terrible at free throws!',
        '2011-04-05',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/slam-dunk-vol-15.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        125,
        'Slam Dunk, Vol. 16',
        'Takehiko Inoue',
        'Comedy, Coming-of-age, Sports',
        'Thanks to an impressive showing during a scrimmage between Shohoku''s rookie and veteran players, Coach Anzai decides to give Sakuragi a crack at playing center. And though the game reveals several of Sakuragi''s weaknesses, it also highlights just how far his technique has come in a very short amount of time. With but three days until the game against rival school Takezato, Sakuragi is placed on a new and grueling training regimen: he must make 500 shots each and every day!',
        '2011-06-07',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/slam-dunk-vol-16.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        125,
        'Slam Dunk, Vol. 17',
        'Takehiko Inoue',
        'Comedy, Coming-of-age, Sports',
        'As the boys from Shohoku watch from the sidelines, the much-anticipated game between Ryonan High and Kainan High continues to heat up. Kainan superstar Maki''s stellar play helps swing the momentum back in his team''s direction, aided in no small part by a key player from Ryonan getting into foul trouble. However, Captain Akagi and company leave the game early when they receive an alarming bit of news: Coach Anzai has collapsed and is now in the hospital!',
        '2011-08-02',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/slam-dunk-vol-17.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        125,
        'Slam Dunk, Vol. 18',
        'Takehiko Inoue',
        'Comedy, Coming-of-age, Sports',
        'In a white-hot competition, you need your confidence to carry you to victory. In the Shohoku vs. Ryonan game, Akagi, still recovering from an ankle injury, has his confidence shaken when Ryonan''s Uozumi knocks him down. Now doubting his effectiveness, Akagi begins deferring opportunities to his teammates. Ryonan seizes the chance to pull away, leaving Shohoku wondering how they''re going to get their mojo back! Sakuragi''s going to have to try something unthinkable to get Akagi back on his feet and his head in the game!',
        '2011-10-04',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/slam-dunk-vol-18.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        125,
        'Slam Dunk, Vol. 19',
        'Takehiko Inoue',
        'Comedy, Coming-of-age, Sports',
        'Thanks to consecutive three-pointers by Mitsui late in the first half of the game against Ryonan High, Shohoku High ends the half down by only six points. Rukawa''s still got plenty of strength left and he''s going to need it to face Ryonan''s ace, Sendoh. The pressure on Ryonan continues to draw fouls from them--can Shohoku exploit this and pull ahead? Or is Ryonan''s coach Taoka just waiting for Shohoku to trip themselves up?',
        '2011-12-06',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/slam-dunk-vol-19.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        125,
        'Slam Dunk, Vol. 20',
        'Takehiko Inoue',
        'Comedy, Coming-of-age, Sports',
        'Shohoku steadily increases their lead against Ryonan with less than ten minutes remaining in the game. But the all-out attack wears Shohoku down and fatigue is getting the better of them. Without Coach Anzai''s guidance, Shohoku struggles to hold on against Ryonan as their weaknesses are exposed one by one. Sakuragi''s inexperience is one of their biggest and the margin for error is slim with Sakuragi on the court. Is this game going to push Shohoku to the edge of total collapse?',
        '2012-02-07',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/slam-dunk-vol-20.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        125,
        'Slam Dunk, Vol. 21',
        'Takehiko Inoue',
        'Comedy, Coming-of-age, Sports',
        'It’s do or die for the Shohoku High School Basketball Team! If they want a spot in the Nationals, they need to win this game. As the second half winds down, Shohoku hangs on to a one-point lead over Ryonan despite Mitsui’s collapse. Ryonan keeps the pressure on with their best players, Uozumi, Fukuda and Sendoh, giving it all they’ve got. Sakuragi steps up defensively, and now he’s Shohoku’s last hope of staying alive in the tournament, but is he up to the challenge?',
        '2012-04-03',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/slam-dunk-vol-21.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        125,
        'Slam Dunk, Vol. 22',
        'Takehiko Inoue',
        'Comedy, Coming-of-age, Sports',
        'For the Shohoku High players, the past echoes in the present as Rukawa learns something about Coach Anzai that leaves him determined to be the best high school player in Japan. With ten days remaining until the start of the national tournament, Coach Anzai sends the Shohoku High team to Shizuoka for a week of practice with another local team. But Sakuragi stays behind for a special practice session that will push him to the limit and improve his individual skills for the crucial games ahead.',
        '2012-06-05',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/slam-dunk-vol-22.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        125,
        'Slam Dunk, Vol. 23',
        'Takehiko Inoue',
        'Comedy, Coming-of-age, Sports',
        'Now that they’ve made it to the Nationals, Shohoku learns exactly where they rank in the overall standings compared to some of the other teams, and they don’t like it! Shocked to learn that they’re only a C-ranked team, they’ve got to get their game on to beat their A-ranked first round opponent, Toyotama. Even if they beat Toyotama, Shohoku’s opponent in the second round is last year’s champion, Sanno Kogyo. For Sakuragi, Akagi, Rukawa and the boys of Shohoku High, the real game begins now!',
        '2012-08-07',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/slam-dunk-vol-23.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        125,
        'Slam Dunk, Vol. 24',
        'Takehiko Inoue',
        'Comedy, Coming-of-age, Sports',
        'It’s the second half of Shohoku’s debut game in the National Championship. Toyotama boasts the top three scorers from the Osaka regionals, and they’re bent on nothing less than crushing Shohoku! But Coach Anzai’s got a plan: steal the ball, run and score, facing Toyotama’s run-and-gun style head on! If Shohoku can’t beat Toyotama at their best game, what chance do they have of beating last year’s champion Sannoh in the next round?',
        '2012-10-02',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/slam-dunk-vol-24.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        125,
        'Slam Dunk, Vol. 25',
        'Takehiko Inoue',
        'Comedy, Coming-of-age, Sports',
        'After watching a video of Sannoh’s semifinal game from the previous year, the Shohoku players, except Sakuragi of course, are feeling nervous—three of Sannoh’s starters this year played on that championship team. To make things worse, the stands are filled with Sannoh supporters eager to see their favorite rack up an easy win against Shohoku. But Coach Anzai’s been here before and he knows his players, instructing them to lead off with a surprise attack that lets Sannoh know that Shohoku’s in the house, and they aren’t going out without a fight!',
        '2012-12-04',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/slam-dunk-vol-25.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        125,
        'Slam Dunk, Vol. 26',
        'Takehiko Inoue',
        'Comedy, Coming-of-age, Sports',
        'With a slight lead thanks to Mitsui, Shohoku has their hands full as the game against Sannoh heats up. Sannoh’s coach Domoto sends in Mikio, a player whose strength and size make up for his lack of experience. Coach Anzai counters by telling Shohoku to run their offense through Sakuragi, and the game becomes a battle between the two inexperienced power players. What Sannoh thought would be an easy win for them is turning out to be a lot more than they bargained for—Shohoku’s here and they mean to go all the way to the top!',
        '2013-02-05',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/slam-dunk-vol-26.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        125,
        'Slam Dunk, Vol. 27',
        'Takehiko Inoue',
        'Comedy, Coming-of-age, Sports',
        'As the game against Sannoh heads into the second half, Shohoku struggles to keep up. Sannoh’s coach Domoto isn’t about to let Shohoku think they can stage an upset and lets loose his team’s explosive offense. With Shohoku on the ropes and Sakuragi upset by a substitution, the players start feeling completely outmatched, and even Akagi begins having doubts. But Coach Anzai hasn’t given up yet, and he begins priming Sakuragi on the sidelines for a comeback!',
        '2023-04-02',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/slam-dunk-vol-27.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        125,
        'Slam Dunk, Vol. 28',
        'Takehiko Inoue',
        'Comedy, Coming-of-age, Sports',
        'With Sannoh pulling away with a big lead on the scoreboard in the second half, Shohoku is looking clearly outmatched. With the team foundering, Sakuragi decides he’s got to get everyone fired up and boldly declares that he’s going to take Sannoh down. Shohoku still has a long way to go, and Akagi himself needs to find a way to overcome Kawata’s strong defense. But if Shohoku can find their rhythm, they just might get back in the game.',
        '2013-06-04',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/slam-dunk-vol-28.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        125,
        'Slam Dunk, Vol. 29',
        'Takehiko Inoue',
        'Comedy, Coming-of-age, Sports',
        'With seven minutes left in the second half, Shohoku slowly chips away at Sannoh’ s large lead thanks to Sakuragi’s rebounds. But Sannoh’s star player Sawakita isn’t going to sit still for that! Faced with an apparently unstoppable opponent, Rukawa and Sakuragi both have to dig deep to understand themselves and their own game, and become the basketball players they were meant to be!',
        '2013-08-06',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/slam-dunk-vol-29.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        125,
        'Slam Dunk, Vol. 30',
        'Takehiko Inoue',
        'Comedy, Coming-of-age, Sports',
        'The second half is winding down and Shohoku is working harder than they ever have before to close the seemingly impossible lead Sannoh has over them. Rukawa has found something inside him and continues to evolve as a player, and Sakuragi is totally in his own zone. But will pushing themselves beyond their limits lead Shohoku to victory or ruin?',
        '2013-10-01',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/slam-dunk-vol-30.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        125,
        'Slam Dunk, Vol. 31',
        'Takehiko Inoue',
        'Comedy, Coming-of-age, Sports',
        'With only a minute left in the game, the players of Shohoku High have closed the gap on the scoreboard with a supreme effort that has the crowd on its feet. Sannoh, the reigning champions, are still in the lead, but the game now hangs in the balance, and it isn’t over until the last whistle blows. Both teams know this is it—time to lay everything on the line and no holding back, because only one team will leave the court victorious!',
        '2013-12-03',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/slam-dunk-vol-31.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        126,
        'Demon Slayer, Vol. 1',
        'Koyoharu Gotouge',
        'Action, Drama, Fantasy',
        'Learning to destroy demons won’t be easy, and Tanjiro barely knows where to start. The surprise appearance of another boy named Giyu, who seems to know what’s going on, might provide some answers—but only if Tanjiro can stop Giyu from killing his sister first!',
        '2018-07-03',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/demon-slayer-vol-1.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        126,
        'Demon Slayer, Vol. 2',
        'Koyoharu Gotouge',
        'Action, Drama, Fantasy',
        'During final selection for the Demon Slayer Corps, Tanjiro faces a disfigured demon and uses the techniques taught by his master, Urokodaki! As Tanjiro begins to walk the path of the Demon Slayer, his search for the demon who murdered his family leads him to investigate the disappearances of young girls in a nearby town.',
        '2018-09-04',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/demon-slayer-vol-2.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        126,
        'Demon Slayer, Vol. 3',
        'Koyoharu Gotouge',
        'Action, Drama, Fantasy',
        'Tanjiro and Nezuko cross paths with two powerful demons who fight with magical weapons. Even help from Tamayo and Yushiro may not be enough to defeat these demons who claim to belong to the Twelve Kizuki that directly serve Kibutsuji, the demon responsible for all of Tanjiro’s woes! But if these demons can be defeated, what secrets can they reveal about Kibutsuji?',
        '2018-11-06',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/demon-slayer-vol-3.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        126,
        'Demon Slayer, Vol. 4',
        'Koyoharu Gotouge',
        'Action, Drama, Fantasy',
        'After a fierce battle with a demon inside a maddening house of ever-changing rooms, Tanjiro has a chance to find out about the fighter in the boar-head mask. Who is this passionate swordsman and what does he want? Later, a new mission has Tanjiro and his compatriots heading for Mt. Natagumo and a confrontation with a mysterious and horrifying threat…',
        '2019-01-01',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/demon-slayer-vol-4.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        126,
        'Demon Slayer, Vol. 5',
        'Koyoharu Gotouge',
        'Action, Drama, Fantasy',
        'At Mt. Natagumo, Tanjiro, Zenitsu and Inosuke battle a terrible family of spider demons. Taking on such powerful enemies demands all the skill and luck Tanjiro has as he and his companions fight to rescue Nezuko from the spiders’ web. The battle is drawing in other Demon Slayers but not all of them will leave Mt. Natagumo alive—or in one piece!',
        '2019-03-05',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/demon-slayer-vol-5.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        126,
        'Demon Slayer, Vol. 6',
        'Koyoharu Gotouge',
        'Action, Drama, Fantasy',
        'The members of the Demon Slayer Corps are sworn to destroy demons wherever they find them—but the condition of Tanjiro’s sister, Nezuko, is a problem. What will the Hashira—the leaders of the Demon Slayer Corps—do about Tanjiro protecting his own demonic sister? Meanwhile, Kibutsuji assembles his own minions and intensifies his search for Tanjiro…',
        '2019-05-07',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/demon-slayer-vol-6.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        126,
        'Demon Slayer, Vol. 7',
        'Koyoharu Gotouge',
        'Action, Drama, Fantasy',
        'While under the care of the Demon Slayer Corps, Hashira, Shinobu, Tanjiro, Zenitsu, Inosuke and Nezuko have recovered. They have even learned a new and powerful technique—Total Concentration! They’ll need this new power and all their skill on their next demon-hunting mission aboard the mysterious Infinity Train as it takes them into the dreams of demons!',
        '2019-07-02',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/demon-slayer-vol-7.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        126,
        'Demon Slayer, Vol. 8',
        'Koyoharu Gotouge',
        'Action, Drama, Fantasy',
        'After dealing with several demonic enemies aboard the Infinity Train, Tanjiro, Zenitsu and Inosuke must face the demon spirit of the train itself! Even if they can stop the demon train, the minions of Muzan Kibutsuji are still out there and Tanjiro must continue to improve his strength and skills. Learning the secret of the Hikonami Kagura and Flame Breathing will give him a powerful new advantage.',
        '2019-09-03',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/demon-slayer-vol-8.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        126,
        'Demon Slayer, Vol. 9',
        'Koyoharu Gotouge',
        'Action, Drama, Fantasy',
        'Tanjiro and his friends accompany the Hashira Tengen Uzui to an entertainment district where Tengen’s female ninja agents were gathering information on a demon before they suddenly disappeared. In order to investigate, Tanjiro and the others disguise themselves as women to sneak in! As they close in on their target, the demon reaches out for the courtesans of the district!',
        '2019-11-05',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/demon-slayer-vol-9.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        126,
        'Demon Slayer, Vol. 10',
        'Koyoharu Gotouge',
        'Action, Drama, Fantasy',
        'Despite some comic misunderstandings that almost blew their cover, Tanjiro, Inosuke and Zenitsu have smoked out Daki, a demon that has been devouring the residents of an entertainment district for years. The Hashira Tengen Uzui and his ninja companions engage Daki, but if they cannot handle her, what chance do Tanjiro and his friends have of taking on one of Kibutsuji’s Upper-Rank demons by themselves?',
        '2020-01-07',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/demon-slayer-vol-10.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        126,
        'Demon Slayer, Vol. 11',
        'Koyoharu Gotouge',
        'Action, Drama, Fantasy',
        'The battle against the powerful sibling demons Gyutaro and Daki is not going well. Although finally able to fight alongside Tanjiro against the monsters, Zenitsu, Inosuke and even the Hashira Tengen Uzui may all be overwhelmed. Battling even one of Lord Muzan’s Twelve Kizuki is hard enough—can Tanjiro face two of them alone?',
        '2020-03-03',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/demon-slayer-vol-11.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        126,
        'Demon Slayer, Vol. 12',
        'Koyoharu Gotouge',
        'Action, Drama, Fantasy',
        'For the first time in over 100 years, the upper ranks of Muzan Kibutsuji’s Twelve Kizuki are not full. Angered, Muzan dispatches the survivors on another mission. Elsewhere, Tanjiro journeys to a village of swordsmiths and has to explain how his sword was so badly damaged to Haganezuka, the smith who made it. While Tanjiro waits for his sword to be repaired, enemies close in…',
        '2020-05-05',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/demon-slayer-vol-12.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        126,
        'Demon Slayer, Vol. 13',
        'Koyoharu Gotouge',
        'Action, Drama, Fantasy',
        'The strange shape-shifting demons Hatengu and Gyokko attack Tanjiro and his friends in the hidden village of swordsmiths. The Mist Hashira, Muichiro Tokito, engages the demons, but he’ll need some help from Tanjiro and another Demon Slayer, Genya. It’s bad enough that they have to fight two upper-rank demons, but can they handle a foe who can split itself into four separate bodies and regenerate almost instantly?',
        '2020-06-02',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/demon-slayer-vol-13.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        126,
        'Demon Slayer, Vol. 14',
        'Koyoharu Gotouge',
        'Action, Drama, Fantasy',
        'Tanjiro''s sword is still not ready. The swordsmith Haganezuka tries to concentrate on finishing while Tanjiro and his friends engage the two upper-rank demons, Hantengu and Gyokko, in a ferocious battle. Hantengu continues to create different forms to attack the Demon Slayers. Meanwhile, the Mist Hashira Tokito regains his memories of the past and confronts Gyokko, but what will these memories reveal?',
        '2020-07-07',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/demon-slayer-vol-14.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        126,
        'Demon Slayer, Vol. 15',
        'Koyoharu Gotouge',
        'Action, Drama, Fantasy',
        'Tanjiro finally chases down the main body of the upper-rank demon Hantengu. However, dawn is approaching, and the rising sun is a threat to Nezuko. Tanjiro''s concern for his sister is a distraction from the focus he needs to fight Hantengu, and if he hesitates it could be the last mistake he ever makes! Elsewhere, Tamayo ponders the nature of Nezuko''s curse and how she could be so different from other demons.',
        '2020-08-04',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/demon-slayer-vol-15.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        126,
        'Demon Slayer, Vol. 16',
        'Koyoharu Gotouge',
        'Action, Drama, Fantasy',
        'Tanjiro goes to see the Stone Hashira, Himejima, who intends to prepare him for the battles to come. The training to become a Hashira—a high-ranking member of the Demon Slayer Corps—is intense and demanding, and earning Himejima’s approval seems impossible, but Tanjiro won’t give up! Meanwhile, the demon lord Muzan continues to search for the location of Nezuko and Ubuyashiki.',
        '2020-09-01',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/demon-slayer-vol-16.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        126,
        'Demon Slayer, Vol. 17',
        'Koyoharu Gotouge',
        'Action, Drama, Fantasy',
        'The Demon Slayer Corps plunges into Infinity Castle to confront Muzan. Shinobu engages in a fierce fight against Doma, the Upper Rank 2 demon. Poison doesn’t work on him, so she finds herself in an intense struggle. Will she be able to defeat the demon who killed her older sister?! Then another demon appears before Zenitsu and blocks his way…',
        '2020-10-06',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/demon-slayer-vol-17.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        126,
        'Demon Slayer, Vol. 18',
        'Koyoharu Gotouge',
        'Action, Drama, Fantasy',
        'The battle between Tanjiro, Giyu and Akaza continues. To beat Akaza, Tanjiro must use an advanced technique his father taught him—the Transparent World—which will push him beyond his limitations. Elsewhere in the Infinity Castle, Shinobu, burning with hatred, confronts Doma, the demon who killed her family. Can she take on the powerful demon by herself?',
        '2020-11-03',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/demon-slayer-vol-18.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        126,
        'Demon Slayer, Vol. 19',
        'Koyoharu Gotouge',
        'Action, Drama, Fantasy',
        'The Demon Slayers fight hard to get their blades closer to Muzan’s neck! To avenge her family, Kanao must continue to battle Doma head-on while Iguro and Kanroji find themselves slashing through the shifting rooms of Infinity Castle. Elsewhere, Tokito, Sanemi and Genya come face-to-face with a villain who recognizes Tokito, but Tokito doesn’t know him. Who is this powerful adversary?',
        '2020-12-01',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/demon-slayer-vol-19.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        126,
        'Demon Slayer, Vol. 20',
        'Koyoharu Gotouge',
        'Action, Drama, Fantasy',
        'Their initial confrontation with Kokushibo, the most powerful of Muzan’s demons, has left Tokito severely wounded and Genya cut in half—but still alive! Can his regenerative power heal even this fatal wound? The Hashira Himejima and Sanemi square off with Kokushibo and unleash all the skill they have against him. Himejima is blind, but if he can see into the Transparent World he might have a chance. Who will survive this whirlwind of flashing blades?',
        '2021-02-02',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/demon-slayer-vol-20.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        126,
        'Demon Slayer, Vol. 21',
        'Koyoharu Gotouge',
        'Action, Drama, Fantasy',
        'The Demon Slayers fight hard to get their blades closer to Muzan’s neck! To avenge her family, Kanao must continue to battle Doma head-on while Iguro and Kanroji find themselves slashing through the shifting rooms of Infinity Castle. Elsewhere, Tokito, Sanemi and Genya come face-to-face with a villain who recognizes Tokito, but Tokito doesn’t know him. Who is this powerful adversary?',
        '2020-12-01',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/demon-slayer-vol-21.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        126,
        'Demon Slayer, Vol. 22',
        'Koyoharu Gotouge',
        'Action, Drama, Fantasy',
        'After centuries of preparation and training, the Demon Slayer Corps has come face-to-face with their nemesis, Muzan Kibutsuji. It is a desperate battle and several Demon Slayers have already been killed. Tanjiro himself has engaged Muzan, and, despite giving it everything he has, is taken out of the fight! Although severely injured and near death, he sees a vision of his ancestor that may hold the key to finally destroying Muzan! Can Tanjiro recover enough strength to fight Muzan to the finish?',
        '2021-06-01',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/demon-slayer-vol-22.jpg',
        NULL
    );
INSERT INTO volume (
        manga_id,
        title,
        author,
        genre,
        synopsis,
        publish_Date,
        status,
        cover_image,
        rating
    )
VALUES (
        126,
        'Demon Slayer, Vol. 23',
        'Koyoharu Gotouge',
        'Action, Drama, Fantasy',
        'In an epic confrontation, Tanjiro and his fellow Demon Slayers have fought on through the night, suffering terrible losses against the King of Demons, Muzan Kibutsuji. Dawn is breaking soon, and if they can keep Muzan at bay just a little longer, it will be the end of the centuries-long struggle. But Muzan, who will stop at nothing to destroy the Demon Slayers, unleashes his most terrible powers. If he can’t defeat the Demon Slayers, he may be able to cause them to destroy themselves from within. All fates and destinies will be decided as the sun begins to rise…',
        '2021-08-03',
        NULL,
        'https://mangaunlimitedimages.blob.core.windows.net/manga-vol-covers/demon-slayer-vol-23.jpg',
        NULL
    );