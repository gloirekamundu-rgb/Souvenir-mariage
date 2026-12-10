# Souvenir-mariage — Gloire & Thamar

Site mobile-first de célébration avec programme chronologique, album public piloté par Supabase et livre de souvenirs privé.

## Mise en service Supabase

1. Ouvrir le fichier [`supabase-setup.sql`](supabase-setup.sql), copier tout son contenu, puis le coller dans **Supabase → SQL Editor → New query** et cliquer **Run**. Le script peut être réexécuté sans dupliquer les politiques.
2. Dans **Authentication → Users**, créer/confirmer le compte `gloirekamundu@gmail.com` et choisir son mot de passe privé.
3. Dans **Authentication → URL Configuration**, ajouter à **Redirect URLs** : `https://gloirekamundu-rgb.github.io/Souvenir-mariage/**`.
4. Activer GitHub Pages sur la branche `main`, dossier `/ (root)`, si cela n'a pas déjà été fait.
5. Ouvrir le site, utiliser **Espace des mariés** et se connecter avec le compte créé.

## Fonctions

- Les invités peuvent envoyer nom, lien avec les mariés, message (3 000 caractères), audio enregistré dans le navigateur (2 minutes max.) et jusqu'à 8 photos.
- Les contributions et fichiers invités sont privés. Les visiteurs peuvent seulement déposer des contributions; seules les sessions authentifiées du compte administrateur peuvent les lire. Les médias privés utilisent des buckets non publics et des liens signés temporaires dans l'espace mariés.
- L'espace mariés affiche les contributions avec leur date, permet d'écouter/télécharger les audios et de visualiser/télécharger les photos.
- L'album public ne contient que les photos du couple publiées. L'administrateur peut ajouter, retirer de l'affichage et supprimer des photos.
- Les liens de programme ouvrent Google Maps. Les numéros Mobile Money existants restent affichés; aucun paiement n'est traité ni confirmé automatiquement.

Le site utilise uniquement l'URL de projet et la clé publishable Supabase côté navigateur. Ne publiez jamais de clé `service_role`, clé secrète ou mot de passe. La confidentialité dépend de l'exécution du script SQL et des politiques RLS/Storage. Limiter l'abus anonyme en production avec CAPTCHA / rate limiting avant une diffusion publique.

Le formulaire de souvenirs enregistre maintenant les contributions dans Supabase; il n'envoie pas de courriel automatique.
