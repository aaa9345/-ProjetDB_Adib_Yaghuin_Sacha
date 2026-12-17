create schema projet;
use projet ;

CREATE TABLE equipe(
   e_nom VARCHAR(50),
   e_chef_equipe VARCHAR(50),
   PRIMARY KEY(e_nom)
);

CREATE TABLE thématique(
   t_type VARCHAR(50),
   PRIMARY KEY(t_type)
);

CREATE TABLE language_(
   l_nom VARCHAR(50),
   l_version VARCHAR(50),
   PRIMARY KEY(l_nom)
);

CREATE TABLE Utilisateur(
   u_email VARCHAR(50) NOT NULL,
   u_pseudo VARCHAR(50),
   u_statut VARCHAR(50),
   u_mot_de_passe VARCHAR(50),
   u_date_inscription DATE,
   u_etablissement VARCHAR(50),
   u_date_equipe_rejoint DATE,
   e_nom VARCHAR(50),
   PRIMARY KEY(u_email),
   FOREIGN KEY(e_nom) REFERENCES equipe(e_nom)
);

CREATE TABLE Concours(
   c_id VARCHAR(50),
   c_nom VARCHAR(50) NOT NULL,
   c_description VARCHAR(50),
   c_date_début DATE,
   c_heure_debut TIME,
   c_durée VARCHAR(50),
   u_email VARCHAR(50) NOT NULL,
   PRIMARY KEY(c_id),
   FOREIGN KEY(u_email) REFERENCES Utilisateur(u_email)
);

CREATE TABLE problème(
   p_id VARCHAR(50),
   p_lettre VARCHAR(50) NOT NULL,
   p_titre VARCHAR(50) NOT NULL,
   p_limite_temps VARCHAR(50),
   p_limite_mémoire VARCHAR(50),
   p_énoncé VARCHAR(50),
   u_email VARCHAR(50) NOT NULL,
   c_id VARCHAR(50) NOT NULL,
   PRIMARY KEY(p_id),
   FOREIGN KEY(u_email) REFERENCES Utilisateur(u_email),
   FOREIGN KEY(c_id) REFERENCES Concours(c_id)
);

CREATE TABLE jeux_de_test(
   j_id VARCHAR(50),
   j_entrée_ VARCHAR(50) NOT NULL,
   j_sortie_attendue VARCHAR(50) NOT NULL,
   j_visible_par_candidat BOOL,
   p_id VARCHAR(50) NOT NULL,
   PRIMARY KEY(j_id),
   FOREIGN KEY(p_id) REFERENCES problème(p_id)
);

CREATE TABLE Soumissions(
   s_id VARCHAR(50),
   s_date DATE,
   s_heure TIME,
   s_code_source VARCHAR(50),
   s_verdict_global VARCHAR(50),
   p_id VARCHAR(50) NOT NULL,
   u_email VARCHAR(50) NOT NULL,
   l_nom VARCHAR(50) NOT NULL,
   e_nom VARCHAR(50) NOT NULL,
   PRIMARY KEY(s_id),
   FOREIGN KEY(p_id) REFERENCES problème(p_id),
   FOREIGN KEY(u_email) REFERENCES Utilisateur(u_email),
   FOREIGN KEY(l_nom) REFERENCES language_(l_nom),
   FOREIGN KEY(e_nom) REFERENCES equipe(e_nom)
);

CREATE TABLE s_inscrit(
   e_nom VARCHAR(50),
   c_id VARCHAR(50),
   date_inscription DATE,
   PRIMARY KEY(e_nom, c_id),
   FOREIGN KEY(e_nom) REFERENCES equipe(e_nom),
   FOREIGN KEY(c_id) REFERENCES Concours(c_id)
);

CREATE TABLE porte_sur(
   p_id VARCHAR(50),
   t_type VARCHAR(50),
   PRIMARY KEY(p_id, t_type),
   FOREIGN KEY(p_id) REFERENCES problème(p_id),
   FOREIGN KEY(t_type) REFERENCES thématique(t_type)
);

CREATE TABLE exclure(
   e_nom VARCHAR(50),
   c_id VARCHAR(50),
   ex_date DATE,
   ex_motif VARCHAR(50),
   PRIMARY KEY(e_nom, c_id),
   FOREIGN KEY(e_nom) REFERENCES equipe(e_nom),
   FOREIGN KEY(c_id) REFERENCES Concours(c_id)
);

CREATE TABLE limite_temps(
   p_id VARCHAR(50),
   l_nom VARCHAR(50),
   l_limite_temps_language VARCHAR(50),
   PRIMARY KEY(p_id, l_nom),
   FOREIGN KEY(p_id) REFERENCES problème(p_id),
   FOREIGN KEY(l_nom) REFERENCES language_(l_nom)
);
