-- Migration 002: Seed baseline data
-- ArtisanConnect MVP — Dakar zones, categories, skills, app settings
-- Date: 2026-05-19

-- ============================================================================
-- 1. CATEGORIES
-- ============================================================================

INSERT INTO categories (name, slug, icon, description, sort_order) VALUES
('Plombier', 'plombier', 'plumbing', 'Installation et réparation de plomberie', 1),
('Électricien', 'electricien', 'electrical', 'Travaux électriques et installations', 2),
('Maçon', 'macon', 'construction', 'Maçonnerie, construction, rénovation', 3),
('Menuisier', 'menuisier', 'carpentry', 'Travaux de menuiserie bois et aluminium', 4),
('Peintre', 'peintre', 'paint', 'Peinture intérieure et extérieure', 5),
('Serrurier', 'serrurier', 'lock', 'Serrurerie, ouverture de portes', 6),
('Climaticien', 'climaticien', 'ac_unit', 'Installation et maintenance de climatisation', 7),
('Jardinier', 'jardinier', 'yard', 'Entretien de jardins et espaces verts', 8),
('Mécanicien', 'mecanicien', 'build', 'Réparation mécanique automobile', 9),
('Technicien électroménager', 'technicien_electromenager', 'home_repair_service', 'Réparation appareils électroménagers', 10),
('Tapissier', 'tapissier', 'chair', 'Tapisserie, ameublement, rénovation', 11),
('Vitrier', 'vitrier', 'blur_on', 'Installation et remplacement de vitres', 12),
('Étancheur', 'etancheur', 'water', 'Étanchéité toitures et terrasses', 13);

-- ============================================================================
-- 2. SKILLS
-- ============================================================================

-- Plombier
INSERT INTO skills (category_id, name, description) VALUES
((SELECT id FROM categories WHERE slug = 'plombier'), 'Réparation fuite', 'Réparation de fuites d''eau'),
((SELECT id FROM categories WHERE slug = 'plombier'), 'Installation compteur', 'Installation et remplacement de compteurs d''eau'),
((SELECT id FROM categories WHERE slug = 'plombier'), 'Débouchage canalisation', 'Débouchage de canalisations et évacuations'),
((SELECT id FROM categories WHERE slug = 'plombier'), 'Installation chauffe-eau', 'Installation et maintenance de chauffe-eau'),
((SELECT id FROM categories WHERE slug = 'plombier'), 'Plomberie salle de bain', 'Installation complète de plomberie salle de bain');

-- Électricien
INSERT INTO skills (category_id, name, description) VALUES
((SELECT id FROM categories WHERE slug = 'electricien'), 'Installation tableau électrique', 'Installation et mise aux normes de tableaux électriques'),
((SELECT id FROM categories WHERE slug = 'electricien'), 'Réparation panne électrique', 'Diagnostic et réparation de pannes électriques'),
((SELECT id FROM categories WHERE slug = 'electricien'), 'Installation luminaires', 'Pose de luminaires et spots'),
((SELECT id FROM categories WHERE slug = 'electricien'), 'Mise à la terre', 'Installation de mise à la terre et protection'),
((SELECT id FROM categories WHERE slug = 'electricien'), 'Câblage complet', 'Câblage électrique complet pour construction neuve');

-- Maçon
INSERT INTO skills (category_id, name, description) VALUES
((SELECT id FROM categories WHERE slug = 'macon'), 'Construction mur', 'Construction de murs en parpaings ou briques'),
((SELECT id FROM categories WHERE slug = 'macon'), 'Enduit et crépi', 'Application d''enduits et crépis'),
((SELECT id FROM categories WHERE slug = 'macon'), 'Dallage', 'Réalisation de dalles béton'),
((SELECT id FROM categories WHERE slug = 'macon'), 'Rénovation façade', 'Rénovation et ravalement de façade');

-- Menuisier
INSERT INTO skills (category_id, name, description) VALUES
((SELECT id FROM categories WHERE slug = 'menuisier'), 'Fabrication porte', 'Fabrication et installation de portes'),
((SELECT id FROM categories WHERE slug = 'menuisier'), 'Fabrication fenêtre', 'Fabrication et pose de fenêtres'),
((SELECT id FROM categories WHERE slug = 'menuisier'), 'Placard sur mesure', 'Conception et fabrication de placards'),
((SELECT id FROM categories WHERE slug = 'menuisier'), 'Meuble cuisine', 'Fabrication de meubles de cuisine');

-- Peintre
INSERT INTO skills (category_id, name, description) VALUES
((SELECT id FROM categories WHERE slug = 'peintre'), 'Peinture intérieure', 'Peinture murs et plafonds intérieurs'),
((SELECT id FROM categories WHERE slug = 'peintre'), 'Peinture extérieure', 'Peinture de façades extérieures'),
((SELECT id FROM categories WHERE slug = 'peintre'), 'Décoration murale', 'Peinture décorative et effets spéciaux');

-- Serrurier
INSERT INTO skills (category_id, name, description) VALUES
((SELECT id FROM categories WHERE slug = 'serrurier'), 'Ouverture de porte', 'Ouverture de portes claquées'),
((SELECT id FROM categories WHERE slug = 'serrurier'), 'Changement serrure', 'Remplacement et installation de serrures'),
((SELECT id FROM categories WHERE slug = 'serrurier'), 'Installation porte blindée', 'Pose de portes blindées de sécurité');

-- Climaticien
INSERT INTO skills (category_id, name, description) VALUES
((SELECT id FROM categories WHERE slug = 'climaticien'), 'Installation climatiseur', 'Installation de climatiseurs split et centraux'),
((SELECT id FROM categories WHERE slug = 'climaticien'), 'Maintenance climatiseur', 'Entretien et recharge de gaz'),
((SELECT id FROM categories WHERE slug = 'climaticien'), 'Réparation panne clim', 'Diagnostic et réparation de pannes');

-- Jardinier
INSERT INTO skills (category_id, name, description) VALUES
((SELECT id FROM categories WHERE slug = 'jardinier'), 'Entretien jardin', 'Tonte, taille, désherbage'),
((SELECT id FROM categories WHERE slug = 'jardinier'), 'Installation irrigation', 'Mise en place de systèmes d''arrosage'),
((SELECT id FROM categories WHERE slug = 'jardinier'), 'Élagage', 'Taille et élagage d''arbres');

-- Mécanicien
INSERT INTO skills (category_id, name, description) VALUES
((SELECT id FROM categories WHERE slug = 'mecanicien'), 'Vidange et entretien', 'Vidange, filtres, niveaux'),
((SELECT id FROM categories WHERE slug = 'mecanicien'), 'Réparation moteur', 'Diagnostic et réparation moteur'),
((SELECT id FROM categories WHERE slug = 'mecanicien'), 'Freins et suspension', 'Remplacement plaquettes, amortisseurs'),
((SELECT id FROM categories WHERE slug = 'mecanicien'), 'Diagnostic électronique', 'Diagnostic avec valise électronique');

-- Technicien électroménager
INSERT INTO skills (category_id, name, description) VALUES
((SELECT id FROM categories WHERE slug = 'technicien_electromenager'), 'Réparation lave-linge', 'Diagnostic et réparation de machines à laver'),
((SELECT id FROM categories WHERE slug = 'technicien_electromenager'), 'Réparation réfrigérateur', 'Réparation de frigos et congélateurs'),
((SELECT id FROM categories WHERE slug = 'technicien_electromenager'), 'Réparation climatiseur mobile', 'Réparation de climatiseurs mobiles');

-- Tapissier
INSERT INTO skills (category_id, name, description) VALUES
((SELECT id FROM categories WHERE slug = 'tapissier'), 'Rénovation canapé', 'Rénovation et rembourrage de canapés'),
((SELECT id FROM categories WHERE slug = 'tapissier'), 'Installation store', 'Pose de stores et rideaux');

-- Vitrier
INSERT INTO skills (category_id, name, description) VALUES
((SELECT id FROM categories WHERE slug = 'vitrier'), 'Remplacement vitre', 'Remplacement de vitres cassées'),
((SELECT id FROM categories WHERE slug = 'vitrier'), 'Installation vitrine', 'Pose de vitrines commerciales');

-- Étancheur
INSERT INTO skills (category_id, name, description) VALUES
((SELECT id FROM categories WHERE slug = 'etancheur'), 'Étanchéité toiture', 'Étanchéité de toitures et terrasses'),
((SELECT id FROM categories WHERE slug = 'etancheur'), 'Traitement infiltration', 'Traitement des infiltrations d''eau');

-- ============================================================================
-- 3. ZONES (Dakar — points GPS centraux approximatifs)
-- ============================================================================

INSERT INTO zones (name, type, coordinates, is_active) VALUES
('Plateau', 'commune', ST_GeogFromText('POINT(-17.4441 14.6928)'), true),
('Médina', 'commune', ST_GeogFromText('POINT(-17.4530 14.6810)'), true),
('Fann', 'commune', ST_GeogFromText('POINT(-17.4630 14.7020)'), true),
('Point E', 'commune', ST_GeogFromText('POINT(-17.4560 14.7100)'), true),
('Almadies', 'commune', ST_GeogFromText('POINT(-17.5100 14.7350)'), true),
('Ngor', 'commune', ST_GeogFromText('POINT(-17.5050 14.7500)'), true),
('Ouakam', 'commune', ST_GeogFromText('POINT(-17.4900 14.7400)'), true),
('Sacré-Cœur', 'commune', ST_GeogFromText('POINT(-17.4600 14.7200)'), true),
('Mermoz', 'commune', ST_GeogFromText('POINT(-17.4550 14.7250)'), true),
('Grand Dakar', 'commune', ST_GeogFromText('POINT(-17.4400 14.7000)'), true),
('Grand Yoff', 'commune', ST_GeogFromText('POINT(-17.4600 14.7500)'), true),
('HLM', 'commune', ST_GeogFromText('POINT(-17.4350 14.7100)'), true),
('Parcelles Assainies', 'commune', ST_GeogFromText('POINT(-17.4200 14.7600)'), true),
('Guédiawaye', 'commune', ST_GeogFromText('POINT(-17.4000 14.7700)'), true),
('Patte d''Oie', 'commune', ST_GeogFromText('POINT(-17.4500 14.6750)'), true),
('Colobane', 'commune', ST_GeogFromText('POINT(-17.4450 14.6850)'), true),
('Yoff', 'commune', ST_GeogFromText('POINT(-17.4800 14.7550)'), true),
('Maristes', 'commune', ST_GeogFromText('POINT(-17.4650 14.7050)'), true),
('Gueule Tapée', 'commune', ST_GeogFromText('POINT(-17.4480 14.6900)'), true),
('Fass', 'commune', ST_GeogFromText('POINT(-17.4500 14.6950)'), true);

-- ============================================================================
-- 4. APP SETTINGS
-- ============================================================================

INSERT INTO app_settings (key, value) VALUES
('monetization_mode', '"off"'),
('credit_price_per_unit', '500'),
('subscription_prices', '{"basic": 5000, "premium": 15000}'),
('request_expiry_hours', '48'),
('booking_auto_cancel_hours', '24'),
('max_displacement_fee', '50000'),
('review_tags', '["ponctuel", "travail_propre", "prix_respecté", "communicatif", "professionnel", "rapide", "materiel_de_qualite", "a_nettoyé_apres", "respectueux", "disponible"]');
