# Souvenir-mariage

Site de mariage Gloire & Thamar avec album photo dynamique géré par Supabase.

## Mise en route de l'album et de l'espace administrateur

1. Dans le tableau de bord Supabase, ouvrez **SQL Editor → New query**.
2. Copiez le contenu de `supabase-setup.sql`, exécutez-le une seule fois, puis vérifiez que la requête s'est terminée sans erreur.
3. Dans Supabase, ouvrez **Authentication → Users** et créez/confirmez le compte `gloirekamundu@gmail.com` avec un mot de passe que vous choisissez. Ne partagez pas ce mot de passe.
4. Ouvrez **Authentication → URL Configuration** et ajoutez l'adresse exacte de votre site GitHub Pages à **Redirect URLs** : `https://gloirekamundu-rgb.github.io/Souvenir-mariage/**`.
5. Publiez le site GitHub Pages depuis **Settings → Pages** si ce n'est pas déjà fait. L'espace mariés se trouve au lien dans le menu.
6. Connectez-vous avec le compte créé, ajoutez une photo JPG, PNG ou WebP (8 Mo maximum), écrivez sa légende et cliquez **Téléverser et publier**. Les visiteurs verront les photos publiées dans l'album.

Le site utilise seulement l'URL Supabase et la clé publishable, prévues pour un usage dans le navigateur. Les droits sont contrôlés par les politiques RLS du script SQL et limités au courriel administrateur. **Ne placez jamais une clé `service_role` ou un mot de passe dans le dépôt.** La clé publishable peut être visible publiquement ; la sécurité repose sur les politiques RLS et Storage.

Le formulaire de souvenirs actuel ouvre le logiciel de messagerie du visiteur ; l'enregistrement de messages dans la base n'est pas encore implémenté.
