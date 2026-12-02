# Planner 2027 : mise en route (≈ 15 min)

## 1. Créer le projet Supabase
1. Sur supabase.com, crée un projet (gratuit).
2. **SQL Editor → New query** : colle tout `schema.sql` → **Run**. Cela crée la table, la sécurité (chaque compte ne voit que ses données), la synchronisation en direct, l'historique de sauvegarde et le bucket privé `planner-images`.
3. **Project Settings → API** : copie la *Project URL* et la clé *anon public*.

## 2. Configurer l'app
Ouvre `index.html`, repère le bloc « SUPABASE : à renseigner » dans le script et remplace les deux valeurs :
```js
const SUPABASE_URL="https://xxxx.supabase.co";
const SUPABASE_ANON_KEY="eyJ...";
```
La clé « anon » est faite pour être publique : la sécurité repose sur les règles RLS du `schema.sql`. Ne mets jamais la clé « service_role » dans le fichier.

## 3. Héberger en HTTPS
Dépose les 5 fichiers (`index.html`, `manifest.webmanifest`, 3 PNG) sur Netlify Drop, Cloudflare Pages, Vercel ou GitHub Pages. Un simple double-clic sur le fichier ne suffit pas pour iPhone/iPad.

## 4. Autoriser l'adresse dans Supabase
**Authentication → URL Configuration** : mets l'adresse de ton site dans *Site URL* et dans *Redirect URLs* (nécessaire pour les e-mails de confirmation et de mot de passe oublié).

## 5. Créer ton compte puis fermer les inscriptions
Ouvre le site, « Créer un compte », confirme l'e-mail. Ensuite, **Authentication → Sign In / Providers → désactive « Allow new users to sign up »** : le planner reste privé.

## 6. iPhone et iPad
Safari → Partager → **Sur l'écran d'accueil**. Connecte-toi une fois sur chaque appareil : tout se synchronise ensuite.

## À savoir
- Tes données déjà saisies dans l'ancien fichier sur un appareil sont reprises au premier login (même navigateur).
- Sauvegarde : locale instantanée, base de données en différé (≈ 1 s). Hors ligne, les modifications attendent et partent au retour du réseau. Il faut avoir ouvert l'app en ligne au moins une fois.
- En cas de modification simultanée sur deux appareils, la plus récente l'emporte pour l'ensemble du planner. `planner_state_history` garde jusqu'à 60 instantanés (au plus un toutes les 6 h) pour restaurer une ancienne version.
- Les images sont réduites (1600 px max) et stockées dans le bucket privé, affichées via des liens temporaires.
