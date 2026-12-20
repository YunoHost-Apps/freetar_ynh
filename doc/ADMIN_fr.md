freetar ne fonctionne qu'à la racine d'un domaine (les modèles amont codent des URLs absolues en dur) : installez-le sur un domaine ou sous-domaine dédié avec le chemin `/`.

Par défaut, les tabs sont récupérées via les instances publiques du proxy freetar. Si ce proxy est injoignable ou refuse votre serveur, activez **Récupérer les tabs directement depuis Ultimate Guitar** dans le panneau de configuration de l'app (cela peut à terme faire limiter l'IP du serveur par Ultimate Guitar).

Le panneau de configuration expose aussi le backend du cache des tabs (mémoire/disque/désactivé), sa durée, et redémarre le service après modification.

Les montées de version se font actuellement manuellement dans le paquet : l'amont publie sur PyPI mais ne tague pas son dépôt Git, le bot d'auto-mise à jour ne peut donc pas le suivre.
