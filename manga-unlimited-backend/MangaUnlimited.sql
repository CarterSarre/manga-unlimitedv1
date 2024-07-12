USE MangaUnlimitedDB;
CREATE TABLE manga (
	manga_id INT IDENTITY PRIMARY KEY,
	title VARCHAR(255) NOT NULL,
	author VARCHAR(255) NOT NULL,
	genre VARCHAR(255) NOT NULL,
	publish_Date DATE,
	cover_image VARCHAR(255) NOT NULL,
	rating DECIMAL(2, 1)
);
CREATE TABLE volume (
	volume_id INT IDENTITY PRIMARY KEY,
	manga_id INT REFERENCES manga (manga_id),
	title VARCHAR(255) NOT NULL,
	author VARCHAR(255) NOT NULL,
	genre VARCHAR(255) NOT NULL,
	description TEXT,
	status VARCHAR(50),
	cover_image VARCHAR(255) NOT NULL,
	rating DECIMAL(2, 1)
);
CREATE TABLE users (
	user_id INT IDENTITY PRIMARY KEY,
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
	rating_id INT IDENTITY PRIMARY KEY,
	user_id INT REFERENCES users (user_id),
	manga_id INT REFERENCES manga (manga_id),
	rating DECIMAL(2, 1),
	UNIQUE (user_id, manga_id)
);
CREATE TABLE user_ratings_volume (
	rating_id INT IDENTITY PRIMARY KEY,
	user_id INT REFERENCES users (user_id),
	volume_id INT REFERENCES volume (volume_id),
	rating DECIMAL(2, 1),
	UNIQUE (user_id, volume_id)
);
CREATE TABLE volume_comments (
	comment_id INT IDENTITY PRIMARY KEY,
	volume_id INT REFERENCES volume (volume_id),
	user_id INT REFERENCES users (user_id),
	comment VARCHAR(255) NOT NULL,
	date_posted DATE
);
CREATE TABLE fourm_post (
	post_id INT IDENTITY PRIMARY KEY,
	user_id INT REFERENCES users (user_id),
	title VARCHAR(50) NOT NULL,
	description VARCHAR(300) NOT NULL,
	date_posted DATE
);
CREATE TABLE fourm_comment (
	comment_id INT IDENTITY PRIMARY KEY,
	post_id INT REFERENCES fourm_post (post_id),
	user_id INT REFERENCES users (user_id),
	comment VARCHAR(300) NOT NULL,
	date_posted DATE
);
INSERT INTO manga (
		manga_id,
		title,
		author,
		genre,
		publish_Date,
		cover_image,
		rating
	)
VALUES (
		1,
		'One Piece',
		'Eiichiro Oda',
		'Action',
		'1997-07-22',
		'.jpg',
		NULL
	);
INSERT INTO manga (
		manga_id,
		title,
		author,
		genre,
		publish_Date,
		cover_image,
		rating
	)
VALUES (
		2,
		'Berserk',
		'Kentaro Miura',
		'Dark fantasy',
		'1989-08-25',
		'.jpg',
		NULL
	);
INSERT INTO manga (
		manga_id,
		title,
		author,
		genre,
		publish_Date,
		cover_image,
		rating
	)
VALUES (
		3,
		'Attack on Titan',
		'Hajime Isayama',
		'Dark Fantasy',
		'2009-09-09',
		'.jpg',
		NULL
	);
INSERT INTO manga (
		manga_id,
		title,
		author,
		genre,
		publish_Date,
		cover_image,
		rating
	)
VALUES (
		4,
		'One Punch Man',
		'One',
		'Comedy',
		'2012-06-14',
		'.jpg',
		NULL
	);
INSERT INTO manga (
		manga_id,
		title,
		author,
		genre,
		publish_Date,
		cover_image,
		rating
	)
VALUES (
		5,
		'Chainsaw Man',
		'Tatsuki Fujimoto',
		'Dark Fantasy',
		'2018-12-03',
		'.jpg',
		NULL
	);