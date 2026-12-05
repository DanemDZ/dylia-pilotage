-- Migration 0001 : schéma initial Dylia Pilotage
-- Montants en dinars algériens (DA), stockés en entiers.
-- Dates au format texte ISO : AAAA-MM-JJ (jours) et AAAA-MM (mois).

CREATE TABLE utilisateurs (
  id                  INTEGER PRIMARY KEY AUTOINCREMENT,
  identifiant         TEXT NOT NULL UNIQUE,
  nom                 TEXT NOT NULL,
  mot_de_passe_hash   TEXT NOT NULL,
  mot_de_passe_sel    TEXT NOT NULL,
  role                TEXT NOT NULL CHECK (role IN ('directeur', 'saisie')),
  actif               INTEGER NOT NULL DEFAULT 1 CHECK (actif IN (0, 1)),
  cree_le             TEXT NOT NULL DEFAULT (datetime('now')),
  derniere_connexion  TEXT
);

CREATE TABLE sessions (
  id              INTEGER PRIMARY KEY AUTOINCREMENT,
  jeton_hash      TEXT NOT NULL UNIQUE,
  utilisateur_id  INTEGER NOT NULL REFERENCES utilisateurs(id) ON DELETE CASCADE,
  cree_le         TEXT NOT NULL DEFAULT (datetime('now')),
  expire_le       TEXT NOT NULL
);
CREATE INDEX idx_sessions_expire ON sessions(expire_le);
CREATE INDEX idx_sessions_utilisateur ON sessions(utilisateur_id);

CREATE TABLE familles (
  id               INTEGER PRIMARY KEY AUTOINCREMENT,
  nom              TEXT NOT NULL UNIQUE,
  prix_verrouille  INTEGER NOT NULL DEFAULT 0 CHECK (prix_verrouille IN (0, 1)),
  ordre            INTEGER NOT NULL DEFAULT 0,
  actif            INTEGER NOT NULL DEFAULT 1 CHECK (actif IN (0, 1))
);

CREATE TABLE saisies_jour (
  id            INTEGER PRIMARY KEY AUTOINCREMENT,
  date_jour     TEXT NOT NULL UNIQUE CHECK (date_jour GLOB '[0-9][0-9][0-9][0-9]-[0-9][0-9]-[0-9][0-9]'),
  ca_ttc        INTEGER NOT NULL CHECK (ca_ttc >= 0),
  nb_tickets    INTEGER NOT NULL CHECK (nb_tickets >= 0),
  marge         INTEGER NOT NULL,
  commentaire   TEXT,
  saisi_par     INTEGER REFERENCES utilisateurs(id),
  modifie_par   INTEGER REFERENCES utilisateurs(id),
  cree_le       TEXT NOT NULL DEFAULT (datetime('now')),
  modifie_le    TEXT
);

CREATE TABLE saisies_famille (
  id          INTEGER PRIMARY KEY AUTOINCREMENT,
  date_jour   TEXT NOT NULL REFERENCES saisies_jour(date_jour) ON DELETE CASCADE,
  famille_id  INTEGER NOT NULL REFERENCES familles(id),
  ca_ttc      INTEGER NOT NULL CHECK (ca_ttc >= 0),
  marge       INTEGER NOT NULL,
  quantite    INTEGER CHECK (quantite IS NULL OR quantite >= 0),
  UNIQUE (date_jour, famille_id)
);
CREATE INDEX idx_saisies_famille_famille ON saisies_famille(famille_id, date_jour);

CREATE TABLE objectifs (
  id          INTEGER PRIMARY KEY AUTOINCREMENT,
  periode     TEXT NOT NULL CHECK (periode GLOB '[0-9][0-9][0-9][0-9]-[0-9][0-9]'),
  type        TEXT NOT NULL CHECK (type IN ('ca_ttc', 'nb_tickets', 'marge')),
  famille_id  INTEGER REFERENCES familles(id),
  valeur      INTEGER NOT NULL CHECK (valeur >= 0),
  cree_le     TEXT NOT NULL DEFAULT (datetime('now')),
  modifie_le  TEXT
);
-- Un seul objectif par période, type et famille (NULL = objectif global)
CREATE UNIQUE INDEX idx_objectifs_unique ON objectifs(periode, type, COALESCE(famille_id, 0));

CREATE TABLE parametres (
  cle         TEXT PRIMARY KEY,
  valeur      TEXT NOT NULL,
  description TEXT,
  modifie_le  TEXT
);

CREATE TABLE analyses (
  id                  INTEGER PRIMARY KEY AUTOINCREMENT,
  date_jour           TEXT NOT NULL UNIQUE,
  regles_declenchees  TEXT NOT NULL DEFAULT '[]',
  recommandations     TEXT NOT NULL DEFAULT '[]',
  cree_le             TEXT NOT NULL DEFAULT (datetime('now'))
);

CREATE TABLE journal_audit (
  id              INTEGER PRIMARY KEY AUTOINCREMENT,
  utilisateur_id  INTEGER REFERENCES utilisateurs(id),
  action          TEXT NOT NULL,
  entite          TEXT NOT NULL,
  entite_id       TEXT,
  avant           TEXT,
  apres           TEXT,
  cree_le         TEXT NOT NULL DEFAULT (datetime('now'))
);
CREATE INDEX idx_audit_date ON journal_audit(cree_le);
CREATE INDEX idx_audit_entite ON journal_audit(entite, entite_id);
