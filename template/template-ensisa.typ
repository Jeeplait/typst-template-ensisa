// =============================================================================
// Template Typst — ENSISA (rapports, comptes rendus de TP, projets)
//
// Adapté du template Typst « Université de La Réunion »
// https://github.com/thibautfontaine-univ/typst-template-univ-reunion (MIT)
// lui-même inspiré de silky-report-insa
// https://typst.app/universe/package/silky-report-insa
// =============================================================================

// =============================================================================
// COULEURS ET CONSTANTES — reprises des logos UHA et ENSISA
// =============================================================================

#let couleur-principale = rgb("#004996")  // Bleu foncé UHA (titres, bandeaux)
#let couleur-secondaire = rgb("#005da8")  // Bleu ENSISA (sous-titres)
#let couleur-accent = rgb("#009fe3")      // Cyan UHA (accents, puces, questions)
#let couleur-bleu-clair = rgb("#8ba7d3")  // Bleu clair ENSISA (filets, détails)
#let couleur-jaune = rgb("#ffd501")       // Jaune ENSISA (touche décorative)
#let couleur-gris = rgb("#6b7280")        // Texte secondaire

#let police-texte = ("Raleway", "Libertinus Serif")
#let police-titres = ("Playfair Display", "Libertinus Serif")

#let etablissement-defaut = "ENSISA"
// Logos fournis dans img/ (chemins relatifs à ce fichier). Mettre `none` pour les masquer.
#let logo-ensisa-defaut = "../img/logo_ensisa.png"
#let logo-uha-defaut = "../img/logo_uha.png"
#let etablissement-complet-defaut = "École Nationale Supérieure d'Ingénieurs Sud Alsace"

// =============================================================================
// FONCTIONS UTILITAIRES
// =============================================================================

/// Traduit un texte selon la langue
#let traduire(lang, fr: none, en: none) = {
  if lang == "fr" { fr } else { en }
}

/// Filet décoratif avec point jaune (clin d'œil au point du « i » ENSISA)
#let filet-decoratif(longueur: 40%, epaisseur: 2pt) = box(width: longueur, height: 8pt, {
  place(horizon + left, line(length: 100%, stroke: epaisseur + couleur-principale))
  place(horizon + center, circle(radius: 4pt, fill: couleur-jaune, stroke: 1.5pt + white))
})

/// Affiche une date (datetime ou texte libre)
#let formater-date(date, format: "[day]/[month]/[year]") = {
  if date == none { none } else if type(date) == datetime { date.display(format) } else { date }
}

/// Affiche un logo à la hauteur voulue.
/// - texte : chemin d'un fichier, relatif à CE template (utilisé pour les logos fournis)
/// - contenu : `image("mon-logo.png")` écrit dans ton document (chemin relatif à TON fichier)
#let afficher-logo(logo, hauteur) = {
  if type(logo) == str { image(logo, height: hauteur) } else { set image(height: hauteur); logo }
}

/// Affiche un logo, ou à défaut le nom de l'établissement en texte
#let logo-ou-texte(logo, hauteur, texte, couleur: couleur-principale) = {
  if logo != none {
    afficher-logo(logo, hauteur)
  } else if texte != none {
    text(font: police-titres, size: hauteur * 0.45, weight: "bold", fill: couleur, texte)
  }
}

// =============================================================================
// PAGE DE COUVERTURE
// =============================================================================

/// Page de couverture pleine page (rapports, projets, comptes rendus longs)
/// - logo-ecole / logo-partenaire : chemins des logos (facultatifs, relatifs à TON fichier .typ)
/// - etablissement : texte affiché si aucun logo n'est fourni
/// - type-document : « Compte rendu de TP », « Rapport de projet », « Rapport de stage »...
/// - matiere : module / UE (ex : « Réseaux — R2.04 »)
/// - numero : numéro du TP ou du projet (facultatif)
/// - auteurs, groupe, encadrants, formation, annee-universitaire, date
/// - style : "moderne", "classique" ou "minimaliste"
#let page-couverture(
  logo-ecole: logo-ensisa-defaut,
  logo-partenaire: logo-uha-defaut,
  etablissement: etablissement-defaut,
  titre: "",
  sous-titre: none,
  type-document: none,
  matiere: none,
  numero: none,
  auteurs: (),
  groupe: none,
  encadrants: none,
  formation: none,
  annee-universitaire: none,
  date: none,
  style: "moderne",
) = {
  set page(margin: 0pt, header: none, footer: none)
  set text(font: police-texte, lang: "fr")

  let ligne-type = {
    let morceaux = ()
    if type-document != none { morceaux.push(type-document) }
    if numero != none { morceaux.push("n°" + str(numero)) }
    morceaux.join(" ")
  }

  let bloc-personnes(taille: 14pt, gris: 12pt) = {
    if auteurs.len() > 0 {
      text(size: gris, fill: couleur-gris)[Réalisé par]
      v(6pt)
      for auteur in auteurs { text(size: taille, weight: "medium", auteur); linebreak() }
      if groupe != none { v(2pt); text(size: gris, fill: couleur-gris)[Groupe #groupe] }
    }
    if encadrants != none and encadrants.len() > 0 {
      v(20pt)
      text(size: gris, fill: couleur-gris)[Encadré par]
      v(6pt)
      for encadrant in encadrants { text(size: taille, encadrant); linebreak() }
    }
  }

  let bloc-infos = {
    if formation != none { text(weight: "medium", formation); linebreak() }
    if annee-universitaire != none { text(fill: couleur-gris)[Année universitaire #annee-universitaire]; linebreak() }
    if date != none { text(fill: couleur-gris, formater-date(date, format: "[day]/[month]/[year]")) }
  }

  if style == "moderne" {
    block(width: 100%, height: 100%, {
      // Bandeau supérieur
      place(top + left, block(width: 100%, height: 12%, fill: couleur-principale))
      // Fine bande d'accent
      place(top + left, dy: 12%, block(width: 100%, height: 4pt, fill: couleur-accent))

      // Logos (ou nom de l'école en texte)
      place(top + left, dx: 40pt, dy: 18pt,
        if logo-ecole != none {
          block(fill: white, radius: 8pt, inset: 8pt, afficher-logo(logo-ecole, 50pt))
        } else {
          block(inset: (y: 10pt), {
            text(font: police-titres, size: 26pt, weight: "bold", fill: white, etablissement)
          })
        }
      )
      if logo-partenaire != none {
        place(top + right, dx: -40pt, dy: 18pt,
          block(fill: white, radius: 8pt, inset: 8pt, afficher-logo(logo-partenaire, 50pt)))
      }

      // Contenu central
      place(center + horizon, dy: -20pt, block(width: 80%, {
        set align(center)
        if ligne-type != "" {
          text(size: 14pt, fill: couleur-accent, weight: "semibold", tracking: 1pt, upper(ligne-type))
          v(6pt)
        }
        if matiere != none {
          text(size: 12pt, fill: couleur-gris, matiere)
          v(18pt)
        }
        text(font: police-titres, size: 28pt, fill: couleur-principale, weight: "bold", titre)
        if sous-titre != none {
          v(12pt)
          text(size: 16pt, fill: couleur-gris, style: "italic", sous-titre)
        }
        v(36pt)
        filet-decoratif()
        v(36pt)
        bloc-personnes()
      }))

      // Bandeau inférieur
      place(bottom + left, block(width: 100%, height: 14%, fill: couleur-principale.lighten(93%),
        place(center + horizon, { set text(size: 11pt); set align(center); bloc-infos })))
    })
  } else if style == "classique" {
    block(width: 100%, height: 100%, inset: 60pt, {
      grid(columns: (1fr, 1fr), align: (left + horizon, right + horizon),
        logo-ou-texte(logo-ecole, 55pt, etablissement),
        if logo-partenaire != none { afficher-logo(logo-partenaire, 55pt) },
      )
      v(1fr)
      set align(center)
      if ligne-type != "" {
        text(size: 14pt, fill: couleur-principale, smallcaps(ligne-type))
        v(4pt)
      }
      if matiere != none { text(size: 12pt, fill: couleur-gris, matiere) }
      v(16pt)
      block(width: 100%, stroke: (y: 2pt + couleur-principale), inset: 20pt,
        text(font: police-titres, size: 24pt, weight: "bold", fill: couleur-principale, titre))
      if sous-titre != none {
        v(16pt)
        text(size: 14pt, style: "italic", sous-titre)
      }
      v(1fr)
      bloc-personnes(taille: 13pt, gris: 11pt)
      v(1fr)
      set text(size: 11pt)
      bloc-infos
    })
  } else {
    // Minimaliste
    block(width: 100%, height: 100%, inset: 60pt, {
      grid(columns: (1fr, 1fr), align: (left + horizon, right + horizon),
        logo-ou-texte(logo-ecole, 50pt, etablissement),
        if logo-partenaire != none { afficher-logo(logo-partenaire, 50pt) },
      )
      v(1fr)
      if ligne-type != "" {
        text(size: 12pt, fill: couleur-accent, weight: "semibold", upper(ligne-type))
        if matiere != none { text(size: 12pt, fill: couleur-gris)[ — #matiere] }
        v(8pt)
      }
      text(font: police-titres, size: 32pt, weight: "bold", fill: couleur-principale, titre)
      if sous-titre != none {
        v(12pt)
        text(size: 16pt, fill: couleur-gris, sous-titre)
      }
      v(40pt)
      for auteur in auteurs { text(size: 14pt, auteur); linebreak() }
      if groupe != none { text(size: 11pt, fill: couleur-gris)[Groupe #groupe] }
      v(1fr)
      text(size: 11pt, fill: couleur-gris, bloc-infos)
    })
  }

  pagebreak()
}

// =============================================================================
// EN-TÊTE COMPACT (comptes rendus de TP courts, sans page de couverture)
// =============================================================================

/// Cartouche compact à placer en haut de la première page d'un compte rendu
#let entete-tp(
  logo-ecole: logo-ensisa-defaut,
  logo-partenaire: logo-uha-defaut,
  etablissement: etablissement-defaut,
  titre: "",
  type-document: "Compte rendu de TP",
  matiere: none,
  numero: none,
  auteurs: (),
  groupe: none,
  encadrants: none,
  formation: none,
  date: none,
) = {
  let ligne-type = if numero != none { type-document + " n°" + str(numero) } else { type-document }

  block(width: 100%, breakable: false, {
    // Ligne du haut : logo / formation
    grid(columns: (auto, 1fr, auto), align: (left + horizon, right + horizon, right + horizon),
      column-gutter: 14pt,
      logo-ou-texte(logo-ecole, 36pt, etablissement),
      text(size: 9.5pt, fill: couleur-gris, hyphenate: false, {
        set par(justify: false)
        if formation != none { formation }
        if formation != none and matiere != none { linebreak() }
        if matiere != none { text(weight: "semibold", fill: couleur-principale, matiere) }
      }),
      if logo-partenaire != none { afficher-logo(logo-partenaire, 36pt) },
    )
    v(8pt)
    // Cartouche titre
    block(width: 100%, fill: couleur-principale, radius: (top: 6pt), inset: (x: 16pt, y: 14pt), {
      text(size: 10pt, fill: couleur-jaune, weight: "semibold", tracking: 0.8pt, upper(ligne-type))
      v(4pt)
      text(font: police-titres, size: 20pt, weight: "bold", fill: white, titre)
    })
    // Bande d'informations
    block(width: 100%, fill: couleur-principale.lighten(92%), radius: (bottom: 6pt),
      inset: (x: 16pt, y: 10pt), stroke: (top: 3pt + couleur-accent), {
      set text(size: 9.5pt)
      let cellules = ()
      if auteurs.len() > 0 {
        cellules.push([#text(fill: couleur-gris)[Auteur#if auteurs.len() > 1 [s]] \ #auteurs.join(", ")])
      }
      if groupe != none { cellules.push([#text(fill: couleur-gris)[Groupe] \ #groupe]) }
      if encadrants != none and encadrants.len() > 0 {
        cellules.push([#text(fill: couleur-gris)[Encadrant#if encadrants.len() > 1 [s]] \ #encadrants.join(", ")])
      }
      if date != none { cellules.push([#text(fill: couleur-gris)[Date] \ #formater-date(date)]) }
      if cellules.len() > 0 { grid(columns: cellules.len(), column-gutter: 18pt, ..cellules) }
    })
    v(14pt)
  })
}

/// Titre du chapitre courant pour l'en-tête (vide avant le premier chapitre)
#let titre-courant-ou-vide() = {
  let page-actuelle = here().page()
  // Un chapitre qui commence sur cette page est prioritaire
  let sur-la-page = query(heading.where(level: 1)).filter(h => h.location().page() == page-actuelle)
  if sur-la-page.len() > 0 { return sur-la-page.first().body }
  let precedents = query(selector(heading.where(level: 1)).before(here()))
  if precedents.len() > 0 { precedents.last().body }
}

// =============================================================================
// DOCUMENT PRINCIPAL
// =============================================================================

/// Configure le document (à utiliser avec `#show: rapport.with(...)`)
/// - titre : titre court (métadonnées PDF + en-tête de page)
/// - matiere : affichée dans l'en-tête à la place du titre si fournie
/// - auteurs, date, lang ("fr" / "en")
/// - resume / mots-cles / abstract / keywords : facultatifs
/// - toc : table des matières (défaut : true)
/// - compact : true pour un compte rendu de TP (pas de saut de page avant chaque
///   chapitre, titres plus petits). Défaut : false (rapport)
/// - bibliographie : `bibliography("refs.bib")` (facultatif, chemin relatif à TON fichier)
#let rapport(
  titre: "",
  matiere: none,
  auteurs: (),
  date: none,
  lang: "fr",
  resume: none,
  mots-cles: none,
  abstract: none,
  keywords: none,
  toc: true,
  compact: false,
  numerotation: "1.1.",
  bibliographie: none,
  style-bibliographie: "ieee",
  body,
) = {
  set document(
    title: titre,
    author: auteurs,
    date: if type(date) == datetime { date } else { auto },
  )

  set text(font: police-texte, size: 11pt, lang: lang)
  set par(justify: true, leading: 0.7em, spacing: 1.1em)
  set list(indent: 0.6em, marker: (text(fill: couleur-accent)[•], text(fill: couleur-accent)[‣], [–]))
  set enum(indent: 0.6em)
  set math.equation(numbering: "(1)")

  // Le cartouche de la 1re page (couverture ou entete-tp) remplace l'en-tête
  set page(
    paper: "a4",
    margin: (x: 2.5cm, top: 2.5cm, bottom: 2.5cm),
    header: context {
      if counter(page).get().first() > 1 {
        set text(size: 9pt, fill: couleur-gris)
        grid(columns: (1fr, auto), align: (left, right),
          if matiere != none { matiere } else { titre },
          titre-courant-ou-vide(),
        )
        v(-5pt)
        line(length: 100%, stroke: 0.5pt + couleur-gris.lighten(50%))
      }
    },
    footer: context {
      set text(size: 9pt, fill: couleur-gris)
      line(length: 100%, stroke: 0.5pt + couleur-gris.lighten(50%))
      v(-5pt)
      grid(columns: (1fr, auto, 1fr), align: (left, center, right),
        if auteurs.len() > 0 { auteurs.join(", ") },
        text(fill: couleur-principale, weight: "semibold")[
          #counter(page).display() / #counter(page).final().first()
        ],
        formater-date(date),
      )
    },
  )

  // ---- Titres ---------------------------------------------------------------
  set heading(numbering: numerotation)

  let numero-titre(it, espace) = if it.numbering != none {
    counter(heading).display(it.numbering)
    h(espace)
  }

  show heading.where(level: 1): it => {
    if not compact { pagebreak(weak: true) }
    v(if compact { 14pt } else { 20pt })
    block(width: 100%, sticky: true, {
      text(font: police-titres, size: if compact { 17pt } else { 22pt }, weight: "bold",
        fill: couleur-principale, { numero-titre(it, 10pt); it.body })
      v(if compact { 2pt } else { 6pt })
      line(length: 100%, stroke: (if compact { 1.2pt } else { 2pt }) + couleur-principale)
    })
    v(if compact { 6pt } else { 14pt })
  }

  show heading.where(level: 2): it => {
    v(if compact { 10pt } else { 14pt })
    block(sticky: true, text(font: police-titres, size: if compact { 14pt } else { 16pt },
      weight: "bold", fill: couleur-secondaire, { numero-titre(it, 8pt); it.body }))
    v(4pt)
  }

  show heading.where(level: 3): it => {
    v(10pt)
    block(sticky: true, text(font: police-titres, size: 12.5pt, weight: "semibold",
      fill: couleur-accent.darken(10%), { numero-titre(it, 6pt); it.body }))
    v(3pt)
  }

  show heading.where(level: 4): it => {
    v(6pt)
    block(sticky: true, text(weight: "bold", it.body))
  }

  // ---- Liens, code, figures, tableaux ---------------------------------------
  show link: set text(fill: couleur-secondaire)
  show ref: set text(fill: couleur-secondaire)

  show raw: set text(font: ("DejaVu Sans Mono",), size: 9pt)
  show raw.where(block: true): it => {
    if it.lang in ("terminal", "term", "console") {
      // Bloc « terminal » sombre : ```terminal
      block(width: 100%, fill: rgb("#1e1e2e"), radius: 4pt, inset: 10pt, {
        set text(fill: rgb("#cdd6f4"))
        set par(justify: false)
        set align(left)
        it
      })
    } else {
      block(width: 100%, fill: couleur-principale.lighten(95%),
        stroke: 0.8pt + couleur-principale.lighten(75%), radius: 4pt, inset: 10pt, {
        set par(justify: false)
        set align(left)
        it
      })
    }
  }
  show raw.where(block: false): box.with(
    fill: couleur-principale.lighten(91%), inset: (x: 3pt), outset: (y: 3pt), radius: 2pt,
  )

  show figure.where(kind: table): set figure.caption(position: top)
  show figure.caption: it => {
    set text(size: 9.5pt)
    text(weight: "bold", fill: couleur-principale)[#it.supplement #context it.counter.display(it.numbering)]
    [ — ]
    it.body
  }
  show figure: set block(spacing: 1.4em)

  set table(
    stroke: (x, y) => (
      bottom: 0.5pt + couleur-gris.lighten(50%),
      top: if y == 0 { none } else { 0.5pt + couleur-gris.lighten(50%) },
    ),
    inset: 7pt,
    fill: (x, y) => if y == 0 { couleur-principale } else if calc.even(y) { couleur-principale.lighten(95%) },
  )
  show table.cell.where(y: 0): set text(weight: "bold", fill: white)
  show table: set par(justify: false)

  // ---- Table des matières ---------------------------------------------------
  show outline.entry.where(level: 1): it => {
    v(6pt, weak: true)
    strong(it)
  }

  // ---- Résumé / Abstract ----------------------------------------------------
  let bloc-resume(titre-bloc, couleur, contenu, label-mots, mots) = block(
    width: 100%, stroke: (left: 3pt + couleur), inset: (left: 15pt, y: 10pt), {
      text(weight: "bold", size: 12pt, fill: couleur, titre-bloc)
      v(6pt)
      text(size: 10pt, contenu)
      if mots != none {
        v(6pt)
        text(weight: "bold", size: 10pt, label-mots)
        text(size: 10pt, style: "italic", mots)
      }
    },
  )

  if resume != none {
    bloc-resume("Résumé", couleur-principale, resume, "Mots-clés : ", mots-cles)
    v(14pt)
  }
  if abstract != none {
    bloc-resume("Abstract", couleur-secondaire, abstract, "Keywords: ", keywords)
  }
  if (resume != none or abstract != none) and not compact { pagebreak() }

  if toc {
    outline(title: traduire(lang, fr: "Table des matières", en: "Contents"), indent: auto, depth: 3)
    if not compact { pagebreak() } else { v(10pt) }
  }

  body

  if bibliographie != none {
    if not compact { pagebreak(weak: true) }
    set text(size: 10pt)
    set bibliography(style: style-bibliographie, title: traduire(lang, fr: "Références", en: "References"))
    if type(bibliographie) == str {
      panic("bibliographie : passe `bibliography(\"refs.bib\")` plutôt qu'un chemin texte (le chemin serait relatif au template)")
    }
    bibliographie
  }
}

// =============================================================================
// COMPOSANTS POUR LES COMPTES RENDUS DE TP
// =============================================================================

#let compteur-question = counter("question-tp")

/// Énoncé d'une question de TP, numéroté automatiquement
/// (`numero:` pour forcer un numéro, ex : "2.b")
#let question(numero: auto, corps) = {
  if numero == auto { compteur-question.step() }
  block(width: 100%, above: 1.2em, below: 0.6em, breakable: false,
    grid(columns: (auto, 1fr), column-gutter: 10pt,
      box(fill: couleur-accent, radius: 3pt, inset: (x: 6pt, y: 4pt),
        text(size: 9pt, weight: "bold", fill: white)[
          Q#if numero == auto { context compteur-question.display() } else { numero }
        ]),
      text(style: "italic", fill: couleur-principale.darken(10%), corps),
    ))
}

/// Réponse à une question (encadré léger)
#let reponse(corps) = block(
  width: 100%, inset: (left: 12pt, y: 4pt), stroke: (left: 2pt + couleur-accent.lighten(50%)), corps,
)

/// Remet à zéro la numérotation des questions (ex : nouvel exercice)
#let reinitialiser-questions() = compteur-question.update(0)

/// Étape de manipulation numérotée (« Étape 1 : ... »)
#let compteur-etape = counter("etape-tp")
#let etape(titre, corps) = {
  compteur-etape.step()
  block(width: 100%, above: 1em, {
    text(weight: "bold", fill: couleur-principale)[Étape #context compteur-etape.display() — #titre]
    v(2pt)
    corps
  })
}

/// Bloc de code avec le nom du fichier en onglet
/// Usage : #fichier("docker-compose.yml")[```yaml ... ```]
#let fichier(nom, code) = block(width: 100%, breakable: true, align(left, stack(spacing: 0pt,
  box(fill: couleur-principale, radius: (top: 4pt), inset: (x: 8pt, y: 4pt),
    text(font: ("DejaVu Sans Mono",), size: 8pt, fill: white, nom)),
  code,
)))

/// Boîte d'information : type "info", "note", "astuce", "warning", "danger", "success"
#let info-box(title: none, type: "info", content) = {
  let (fond, bord, icone) = if type == "warning" {
    (rgb("#fef3c7"), rgb("#d97706"), "⚠")
  } else if type == "danger" {
    (rgb("#fee2e2"), rgb("#dc2626"), "✖")
  } else if type == "success" {
    (rgb("#d1fae5"), rgb("#059669"), "✔")
  } else if type == "astuce" {
    (couleur-accent.lighten(88%), couleur-accent.darken(10%), "★")
  } else if type == "note" {
    (couleur-gris.lighten(88%), couleur-gris.darken(20%), "✎")
  } else {
    (couleur-principale.lighten(90%), couleur-principale, "ℹ")
  }
  block(width: 100%, fill: fond, stroke: (left: 3pt + bord), radius: (right: 4pt), inset: 12pt, {
    if title != none {
      text(weight: "bold", fill: bord)[#icone #title]
      v(4pt)
    }
    content
  })
}

/// Encadré « Conclusion du TP » / résultat important
#let resultat(titre: "Résultat", corps) = block(
  width: 100%, fill: couleur-accent.lighten(90%), stroke: 1pt + couleur-accent, radius: 4pt, inset: 12pt, {
    text(weight: "bold", fill: couleur-accent.darken(20%), titre)
    v(4pt)
    corps
  },
)

/// Emplacement réservé pour une capture d'écran pas encore faite
#let capture-a-faire(description, hauteur: 5cm) = rect(
  width: 100%, height: hauteur, stroke: (dash: "dashed", paint: couleur-gris), radius: 4pt,
  align(center + horizon, text(fill: couleur-gris, size: 10pt)[📷 Capture à insérer : #description]),
)

// =============================================================================
// COMPOSANTS GÉNÉRAUX
// =============================================================================

/// Citation mise en évidence
#let citation-block(content, source: none) = block(width: 100%, inset: (x: 20pt, y: 10pt), {
  text(style: "italic", size: 12pt, fill: couleur-gris.darken(20%))[« #content »]
  if source != none {
    v(6pt)
    align(right, text(size: 10pt, fill: couleur-gris)[— #source])
  }
})

/// Page de remerciements (non numérotée)
#let page-remerciements(content) = {
  heading(numbering: none, outlined: false)[Remerciements]
  content
  pagebreak()
}

/// Listes des figures / tableaux / codes
#let liste-figures() = outline(title: "Liste des figures", target: figure.where(kind: image))
#let liste-tableaux() = outline(title: "Liste des tableaux", target: figure.where(kind: table))
#let liste-codes() = outline(title: "Liste des codes", target: figure.where(kind: raw))

/// Glossaire simple : #glossaire((("SIEM", "définition"), ...))
#let glossaire(termes) = {
  heading(numbering: none)[Glossaire]
  for (terme, definition) in termes {
    block(width: 100%, inset: (bottom: 6pt),
      grid(columns: (3cm, 1fr), column-gutter: 8pt,
        text(weight: "bold", fill: couleur-principale, terme), definition))
  }
}

/// Annexes : numérotation A, A.1, ...
/// Usage : #show: annexes   (tout ce qui suit devient une annexe)
#let annexes(body) = {
  pagebreak(weak: true)
  counter(heading).update(0)
  set heading(numbering: "A.1.", supplement: [Annexe])
  body
}

/// Quatrième de couverture (facultative)
#let page-finale(
  logo-centre: none,
  logo-ecole: logo-ensisa-defaut,
  logo-partenaire: logo-uha-defaut,
  etablissement: etablissement-complet-defaut,
  nom: "",
  email: none,
  telephone: none,
  adresse: none,
  site-web: none,
) = {
  pagebreak()
  set page(margin: 0pt, header: none, footer: none)
  block(width: 100%, height: 100%, {
    if logo-centre != none { place(top + center, dy: 50pt, afficher-logo(logo-centre, 80pt)) }
    place(center + horizon, block(width: 70%, {
      set align(center)
      filet-decoratif(longueur: 60%, epaisseur: 1pt)
      v(28pt)
      text(font: police-titres, size: 20pt, weight: "bold", fill: couleur-principale, nom)
      v(20pt)
      set text(size: 11pt, fill: couleur-gris)
      if email != none { text(weight: "medium", fill: couleur-principale, email); linebreak() }
      if telephone != none { v(4pt); telephone; linebreak() }
      if adresse != none { v(4pt); adresse; linebreak() }
      if site-web != none { v(4pt); link(site-web) }
      v(28pt)
      line(length: 60%, stroke: 1pt + couleur-principale)
    }))
    place(bottom + left, block(width: 100%, height: 110pt, fill: couleur-principale, {
      place(top + left, block(width: 100%, height: 4pt, fill: couleur-accent))
      // Logos en cartouches blancs : à gauche / à droite, ou centré s'il n'y en a qu'un
      let cartouche(logo) = block(fill: white, radius: 8pt, inset: 8pt, afficher-logo(logo, 55pt))
      let logos = (logo-ecole, logo-partenaire).filter(l => l != none)
      if logos.len() == 1 {
        place(horizon + center, cartouche(logos.first()))
      } else if logos.len() == 2 {
        place(horizon + left, dx: 30pt, cartouche(logo-ecole))
        place(horizon + right, dx: -30pt, cartouche(logo-partenaire))
      } else {
        place(horizon + center, text(font: police-titres, size: 16pt, weight: "bold", fill: white, etablissement))
      }
    }))
  })
}
