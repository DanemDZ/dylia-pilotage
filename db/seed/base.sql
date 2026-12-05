-- Données de base (idempotent : peut être relancé sans doublons).
-- Familles : liste standard de supermarché, à ajuster plus tard dans les paramètres.
-- Boucherie : prix verrouillé par défaut (aucune baisse de prix recommandée).

INSERT OR IGNORE INTO familles (nom, prix_verrouille, ordre) VALUES
  ('Boucherie',                      1, 1),
  ('Fruits et légumes',              0, 2),
  ('Produits laitiers et crèmerie',  0, 3),
  ('Charcuterie et traiteur',        0, 4),
  ('Boulangerie et pâtisserie',      0, 5),
  ('Épicerie',                       0, 6),
  ('Boissons',                       0, 7),
  ('Surgelés',                       0, 8),
  ('Hygiène et droguerie',           0, 9),
  ('Non alimentaire',                0, 10);

-- Seuils provisoires, modifiables par le Directeur (à confirmer avec vos valeurs réelles).
INSERT OR IGNORE INTO parametres (cle, valeur, description) VALUES
  ('seuil_ecart_objectif_pct', '5',  'Écart négatif par rapport à l''objectif (en %) à partir duquel une alerte est levée'),
  ('seuil_ecart_n1_pct',       '5',  'Écart négatif par rapport à N-1 (en %) à partir duquel une alerte est levée'),
  ('seuil_marge_pct',          '10', 'Taux de marge minimal (en % du CA TTC) en dessous duquel une alerte est levée'),
  ('jours_saisie_manquante',   '1',  'Nombre de jours sans saisie avant rappel');
