# Dylia Pilotage

Application web de pilotage quotidien pour Dylia Market (Tizi-Ouzou).
Stack : Cloudflare Pages (frontend) + Pages Functions (API) + D1 (base SQL), code sur GitHub.

## Commandes

| Commande | Rôle |
|---|---|
| `npm install` | Installe Wrangler |
| `npm run db:migrer:local` | Applique les migrations sur la base locale |
| `npm run db:seed:local` | Charge familles et seuils sur la base locale |
| `npm run dev` | Lance le site en local : http://localhost:8788 |
| `npm test` | Teste le schéma de la base |
| `npm run db:migrer:test` / `db:seed:test` | Base de test (aperçus de la branche `dev`) |
| `npm run db:migrer:prod` / `db:seed:prod` | Base de production |

## Déploiement

- `git push` sur `main` : déploiement en production par Cloudflare Pages.
- `git push` sur `dev` : déploiement d'aperçu (base de test).
- Les migrations D1 sont appliquées à la main (commandes ci-dessus), jamais automatiquement.

## Règles

- Ne jamais committer `.dev.vars` ni de mot de passe.
- Une migration appliquée n'est jamais modifiée : on ajoute un nouveau fichier `000N_...sql`.
