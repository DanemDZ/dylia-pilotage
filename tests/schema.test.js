// Vérifie que les migrations et le seed s'appliquent sur une base SQLite vierge.
import { test } from 'node:test';
import assert from 'node:assert/strict';
import { readFileSync, readdirSync } from 'node:fs';
import { DatabaseSync } from 'node:sqlite';

function baseMigree() {
  const db = new DatabaseSync(':memory:');
  db.exec('PRAGMA foreign_keys = ON;');
  const dossier = new URL('../db/migrations/', import.meta.url);
  for (const f of readdirSync(dossier).filter(n => n.endsWith('.sql')).sort()) {
    db.exec(readFileSync(new URL(f, dossier), 'utf8'));
  }
  db.exec(readFileSync(new URL('../db/seed/base.sql', import.meta.url), 'utf8'));
  return db;
}

test('les tables attendues existent', () => {
  const db = baseMigree();
  const noms = db.prepare("SELECT name FROM sqlite_master WHERE type='table'").all().map(r => r.name);
  for (const t of ['utilisateurs', 'sessions', 'familles', 'saisies_jour', 'saisies_famille',
                   'objectifs', 'parametres', 'analyses', 'journal_audit']) {
    assert.ok(noms.includes(t), `table manquante : ${t}`);
  }
});

test('Boucherie est verrouillée par défaut', () => {
  const db = baseMigree();
  const b = db.prepare("SELECT prix_verrouille FROM familles WHERE nom = 'Boucherie'").get();
  assert.equal(b.prix_verrouille, 1);
});

test('le seed est idempotent', () => {
  const db = baseMigree();
  db.exec(readFileSync(new URL('../db/seed/base.sql', import.meta.url), 'utf8'));
  assert.equal(db.prepare('SELECT COUNT(*) AS n FROM familles').get().n, 10);
});

test('un seul objectif global par période et type', () => {
  const db = baseMigree();
  db.exec("INSERT INTO objectifs (periode, type, valeur) VALUES ('2026-12', 'ca_ttc', 100)");
  assert.throws(() => db.exec("INSERT INTO objectifs (periode, type, valeur) VALUES ('2026-12', 'ca_ttc', 200)"));
});

test('les données de démo du 26/11/2026 sont acceptées', () => {
  const db = baseMigree();
  db.exec("INSERT INTO saisies_jour (date_jour, ca_ttc, nb_tickets, marge) VALUES ('2026-11-26', 2565846, 1452, 288924)");
  assert.equal(db.prepare('SELECT COUNT(*) AS n FROM saisies_jour').get().n, 1);
});
