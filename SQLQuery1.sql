CREATE DATABASE Musica50;

USE Musica50;

CREATE TABLE Artistas (
	id INT NOT NULL PRIMARY KEY,
	nombre VARCHAR(51) NOT NULL,
);

CREATE TABLE Albums (
	id INT NOT NULL PRIMARY KEY,
	nombre VARCHAR(300) NOT NULL,
	artista_id INT FOREIGN KEY REFERENCES Artistas(id),
);

CREATE TABLE Pistas (
	id INT NOT NULL PRIMARY KEY,
	nombre VARCHAR(300) NOT NULL,
	album_id INT FOREIGN KEY REFERENCES Albums(id),
	duracion INT,
	fecha DATE,
	popularidad INT
);

CREATE TABLE Paises (
	id INT NOT NULL PRIMARY KEY,
	avb_nombre VARCHAR(3) NOT NULL,
	nombre VARCHAR(25) NOT NULL
);

CREATE TABLE Pistas_por_paises (
	pais_id INT FOREIGN KEY REFERENCES Paises(id),
	pista_id INT FOREIGN KEY REFERENCES Pistas(id)
);

CREATE TABLE Caracteristicas_pistas (
	pista_id INT FOREIGN KEY REFERENCES Pistas(id),
	bailabilidad FLOAT,
	acustica FLOAT,
	energia FLOAT,
	instrumental FLOAT,
	clave VARCHAR(20),
	vivacidad FLOAT,
	volumen INT,
	modalidad INT,
	habla FLOAT,
	tempo FLOAT,
	compas INT,
	positividad FLOAT
);

SELECT TOP 10 * FROM Temp_Artistas;

DELETE dbo.Artistas;

INSERT INTO dbo.Artistas (id, nombre)
SELECT id, nombre
FROM dbo.Temp_Artistas;

SELECT TOP 10 * FROM dbo.Artistas;

INSERT INTO dbo.Albums(id, nombre, artista_id)
SELECT id, nombre, artistas_id
FROM dbo.TAlbums;


SELECT * FROM dbo.TCaracteristicas_pistas
WHERE Acustica IS NULL;


INSERT INTO dbo.Caracteristicas_pistas (pista_id, bailabilidad, acustica, energia, instrumental, clave, vivacidad, volumen,
modalidad, habla, tempo, compas, positividad)
SELECT pista_id, bailabilidad, acustica, energia, instrumental, clave, vivacidad, volumen,
modalidad, habla, tempo, compas, positividad
FROM dbo.TCaracteristicas_pistas;

INSERT INTO dbo.Pistas (id, nombre, album_id, duracion, fecha, popularidad)
SELECT id, nombre, album_id, duracion, fecha, popularidad
FROM dbo.TPistas;

INSERT INTO dbo.Paises (id, avb_nombre, nombre)
SELECT id, avb_nombre, nombre
FROM dbo.TPaises;

SELECT * FROM dbo.Paises;

SELECT * FROM dbo.TPaises;

UPDATE dbo.TPaises
SET avb_nombre = 'GLO'
WHERE avb_nombre = 'Global';

INSERT INTO dbo.Pistas_por_paises (pais_id, pista_id)
SELECT pais_id, pista_id
FROM dbo.TPistas_por_pais;

CREATE VIEW Pistas_apariciones AS 
SELECT pista_id, COUNT(pista_id) AS apariciones
FROM dbo.Pistas_por_paises
GROUP BY pista_id;

SELECT TOP 10 * FROM Pistas_apariciones ORDER BY apariciones DESC;

SELECT nombre
FROM Pistas
WHERE id IN (
	SELECT TOP 10 pista_id FROM Pistas_apariciones ORDER BY apariciones DESC)
;

SELECT TOP 10 Artistas.nombre, SUM(Pistas_apariciones.apariciones) AS ArtApariciones
FROM Artistas
JOIN Albums ON Albums.artista_id = Artistas.id
JOIN Pistas ON Albums.id = Pistas.album_id
JOIN Pistas_apariciones ON Pistas.id = Pistas_apariciones.pista_id
GROUP BY Artistas.nombre
ORDER BY ArtApariciones DESC;

SELECT Artistas.nombre, COUNT(Pistas_por_paises.pista_id) AS Apariciones
FROM Artistas
JOIN Albums ON Albums.artista_id = Artistas.id
JOIN Pistas ON Albums.id = Pistas.album_id
JOIN Pistas_por_paises ON Pistas.id = Pistas_por_paises.pista_id
JOIN Pistas_apariciones ON Pistas.id = Pistas_apariciones.
JOIN Paises ON Pistas_por_paises.pais_id = Paises.id
WHERE Artistas.nombre = 'Bad Bunny' AND Paises.nombre = 'Peru'
GROUP BY Artistas.nombre;

SELECT TOP 10 Artistas.nombre, COUNT(DISTINCT Pistas_por_paises.pais_id) AS CantPaises
FROM Artistas
JOIN Albums ON Albums.artista_id = Artistas.id
JOIN Pistas ON Albums.id = Pistas.album_id
JOIN Pistas_por_paises ON Pistas.id = Pistas_por_paises.pista_id
JOIN Paises ON Pistas_por_paises.pais_id = Paises.id
GROUP BY Artistas.nombre
ORDER BY CantPaises DESC;

SELECT TOP 20 Artistas.nombre, COUNT(Pistas_apariciones.apariciones) AS Apariciones, COUNT(DISTINCT Pistas_por_paises.pais_id) AS CantPaises
FROM Artistas
JOIN Albums ON Albums.artista_id = Artistas.id
JOIN Pistas ON Albums.id = Pistas.album_id
JOIN Pistas_por_paises ON Pistas.id = Pistas_por_paises.pista_id
JOIN Pistas_apariciones ON Pistas.id = Pistas_apariciones.pista_id
JOIN Paises ON Pistas_por_paises.pais_id = Paises.id
GROUP BY Artistas.nombre
ORDER BY Apariciones DESC;

SELECT COUNT(DISTINCT Pistas_por_paises.pais_id) AS CantPaises
FROM Pistas_por_paises
JOIN Pistas ON Pistas_por_paises.pista_id = Pistas.id
JOIN Albums ON Albums.id = Pistas.album_id
JOIN Artistas ON Albums.artista_id = Artistas.id
JOIN Pistas_apariciones ON Pistas.id = Pistas_apariciones.pista_id
JOIN Paises ON Pistas_por_paises.pais_id = Paises.id
WHERE Artistas.id IN(
	SELECT TOP 20 Artistas.id
	FROM Artistas
	JOIN Albums ON Albums.artista_id = Artistas.id
	JOIN Pistas ON Pistas.album_id = Albums.id
	JOIN Pistas_apariciones ON Pistas.id = Pistas_apariciones.pista_id
	GROUP BY Artistas.nombre
	ORDER BY Apariciones DESC
	)
;
