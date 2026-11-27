#!/bin/sh
# gp.sh get|gen|add NOM — le secret à ajouter arrive par $GP_SECRET (jamais dans argv).
cmd=$1; name=$2
notify() { omarchy-notification-send "Gopass" "$1"; }
case "$name" in ""|-*) notify "Nom invalide"; exit 1;; esac
exists() { gopass ls --flat 2>/dev/null | grep -qxF -- "$name"; }
case "$cmd" in
  get) gopass show -c "$name" >/dev/null 2>&1 && notify "$name copié (45 s)" || notify "Introuvable : $name" ;;
  gen) exists && { notify "$name existe déjà"; exit 1; }
       gopass generate -c "$name" 24 >/dev/null 2>&1 && notify "$name généré et copié" || notify "Échec de la génération" ;;
  add) exists && { notify "$name existe déjà"; exit 1; }
       [ -n "${GP_SECRET:-}" ] || { notify "Mot de passe vide"; exit 1; }
       printf '%s' "$GP_SECRET" | gopass insert "$name" >/dev/null 2>&1 && notify "$name ajouté" || notify "Échec de l'ajout" ;;
esac
