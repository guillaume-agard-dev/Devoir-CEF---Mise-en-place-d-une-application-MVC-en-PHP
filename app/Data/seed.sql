-- Script d'alimentation de la base de données

USE covoit_mvc;

-- A) Agences

INSERT INTO `agencies` (`id`, `name`) VALUES
(9, 'Bordeaux'),
(10, 'Lille'),
(2, 'Lyon'),
(3, 'Marseille'),
(8, 'Montpellier'),
(6, 'Nantes'),
(5, 'Nice'),
(1, 'Paris'),
(12, 'Reims'),
(11, 'Rennes'),
(7, 'Strasbourg'),
(4, 'Toulouse');

-- B) Utilisateurs
-- is_admin = 1 pour un compte admin de demo (mdp à définir ensuite)

INSERT INTO `users` (`id`, `first_name`, `last_name`, `phone`, `email`, `is_admin`) VALUES
(1, 'Alexandre', 'Martin', '0612345678', 'alexandre.martin@email.fr', 1), -- <--Admin
(2, 'Sophie', 'Dubois', '0698765432', 'sophie.dubois@email.fr', 1), -- <--Admin
(3, 'Julien', 'Bernard', '0622446688', 'julien.bernard@email.fr', 0),
(4, 'Camille', 'Moreau', '0611223344', 'camille.moreau@email.fr', 0),
(5, 'Lucie', 'Lefèvre', '0777889900', 'lucie.lefevre@email.fr', 0),
(6, 'Thomas', 'Leroy', '0655443322', 'thomas.leroy@email.fr', 0),
(7, 'Chloé', 'Roux', '0633221199', 'chloe.roux@email.fr', 0),
(8, 'Maxime', 'Petit', '0766778899', 'maxime.petit@email.fr', 0),
(9, 'Laura', 'Garnier', '0688776655', 'laura.garnier@email.fr', 0),
(10, 'Antoine', 'Dupuis', '0744556677', 'antoine.dupuis@email.fr', 0),
(11, 'Emma', 'Lefebvre', '0699887766', 'emma.lefebvre@email.fr', 0),
(12, 'Louis', 'Fontaine', '0655667788', 'louis.fontaine@email.fr', 0),
(13, 'Clara', 'Chevalier', '0788990011', 'clara.chevalier@email.fr', 0),
(14, 'Nicolas', 'Robin', '0644332211', 'nicolas.robin@email.fr', 0),
(15, 'Marine', 'Gauthier', '0677889922', 'marine.gauthier@email.fr', 0),
(16, 'Pierre', 'Fournier', '0722334455', 'pierre.fournier@email.fr', 0),
(17, 'Sarah', 'Girard', '0688665544', 'sarah.girard@email.fr', 0),
(18, 'Hugo', 'Lambert', '0611223366', 'hugo.lambert@email.fr', 0),
(19, 'Julie', 'Masson', '0733445566', 'julie.masson@email.fr', 0),
(20, 'Arthur', 'Henry', '0666554433', 'arthur.henry@email.fr', 0);


-- C) Trajets d’exemple

INSERT INTO `trips` (`id`, `departure_agency_id`, `departure_at`, `arrival_agency_id`, `arrival_at`, `seats_total`, `seats_available`, `created_by_user_id`) VALUES
(1, 1, '2025-10-06 08:00:00', 2, '2025-10-06 11:00:00', 4, 2, 1),
(2, 2, '2025-10-07 09:15:00', 1, '2025-10-07 12:30:00', 3, 1, 2),
(3, 9, '2025-10-08 08:00:00', 8, '2025-10-08 14:00:00', 4, 2, 1),
(4, 6, '2025-10-22 14:20:00', 11, '2025-10-22 18:15:00', 4, 4, 1),
(5, 7, '2025-10-09 07:30:00', 10, '2025-10-09 13:30:00', 4, 1, 3);



-- Définir un mot de passe pour un utilisateur

-- Générer un hash :
-- Dans le terminal (si php est disponible):
-- php -r "echo password_hash('mettre_un_mdp_ici', PASSWORD_DEFAULT), PHP_EOL;"
-- Remplacer => mettre_un_mdp_ici par un vrai mot de passe.
-- Ensuite la commande affiche un hash du type $2y$10$....
-- Mettre à jour TABLE users

UPDATE users SET password_hash = 'COLLER_HASH_ICI' WHERE email = 'example@email.fr';


-- (ex) rendre admin un compte :

UPDATE users SET is_admin = 1 WHERE email = 'example@email.fr';





