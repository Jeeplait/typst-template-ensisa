# Template Typst — ENSISA

Template [Typst](https://typst.app) pour les comptes rendus de TP et les rapports de projet ou de stage, aux couleurs de l'ENSISA et de l'UHA.

Des exemples compilés sont dans [`examples/`](examples) : un [compte rendu de TP](examples/exemple-compte-rendu-tp.pdf), un [rapport complet](examples/exemple-rapport.pdf) et un [rapport de projet](examples/exemple-rapport-projet.pdf).

## Utilisation

1. Installe Typst ([guide](docs/installation-typst.md)) puis récupère le template :

   ```bash
   git clone https://github.com/Jeeplait/template-typst-ensisa.git mon-tp
   cd mon-tp
   ```

2. Crée ton document à la racine, par exemple `mon-tp.typ` (ou pars d'un fichier de `examples/`).

3. Compile :

   ```bash
   typst watch --font-path fonts mon-tp.typ
   ```

   `watch` recompile à chaque sauvegarde. `--font-path fonts` charge les polices fournies.

> Les logos ENSISA et UHA s'affichent par défaut. Pour en changer, passe `logo-ecole: image("mon-logo.png")`, ou `none` pour le masquer. Les chemins de tes images et de ta bibliographie sont relatifs à **ton** fichier `.typ`.

## Compte rendu de TP

```typst
#import "template/template-ensisa.typ": *

#show: rapport.with(
  titre: "TP 3 — Routage",
  auteurs: ("Prénom Nom",),
  date: datetime.today(),
  compact: true,   // pas de saut de page à chaque partie
  toc: false,
)

#entete-tp(
  titre: "Routage statique et dynamique",
  numero: 3,
  matiere: "Réseaux",
  formation: "Informatique et Réseaux, 1re année",
  auteurs: ("Prénom Nom",),
  groupe: "TP2",
  encadrants: ("M. Enseignant",),
  date: datetime.today(),
)

= Objectifs

#question[Quelle commande affiche la table de routage ?]
#reponse[`show ip route`]
```

## Rapport

```typst
#import "template/template-ensisa.typ": *

#page-couverture(
  type-document: "Rapport de projet",
  titre: "Titre du rapport",
  auteurs: ("Prénom Nom",),
  encadrants: ("Mme Encadrante",),
  formation: "Informatique et Réseaux, 2e année",
  annee-universitaire: "2026-2027",
  style: "moderne",   // ou "classique", "minimaliste"
)

#show: rapport.with(
  titre: "Titre court",
  auteurs: ("Prénom Nom",),
  resume: [...],
  bibliographie: bibliography("refs.yml"),   // facultatif
)

= Introduction

#show: annexes   // la suite est numérotée A, B…
= Code source
```

## Composants

| Fonction | Rôle |
|----------|------|
| `#question[...]` / `#reponse[...]` | Question numérotée automatiquement (Q1, Q2…) et sa réponse |
| `#etape("Titre")[...]` | Étape de manipulation numérotée |
| `#fichier("main.c")[```c ...```]` | Code avec le nom du fichier en onglet |
| ```` ```terminal ```` | Bloc de code au style terminal |
| `#info-box(title: "...", type: "info")[...]` | Encadré : `info`, `note`, `astuce`, `warning`, `danger`, `success` |
| `#resultat[...]` | Encadré de résultat / conclusion |
| `#capture-a-faire("...")` | Emplacement réservé pour une capture d'écran |
| `#glossaire(...)`, `#page-remerciements[...]`, `#page-finale(...)` | Pages annexes |

Les couleurs se changent en haut de [`template/template-ensisa.typ`](template/template-ensisa.typ).

## Crédits et licence

Adapté du [template Typst de l'Université de La Réunion](https://github.com/thibautfontaine-univ/typst-template-univ-reunion). Projet personnel, non officiel.

Code sous licence [MIT](LICENSE). Polices sous licence [SIL OFL](fonts/OFL.txt). Les logos appartiennent à l'ENSISA et à l'UHA et ne sont pas couverts par la licence MIT.
