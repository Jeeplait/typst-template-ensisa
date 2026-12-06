// Exemple : compte rendu de TP court (en-tête compact, pas de page de couverture)
// Compilation (depuis la racine du dépôt) :
//   typst compile --root . --font-path fonts examples/exemple-compte-rendu-tp.typ

#import "../template/template-ensisa.typ": *

#show: rapport.with(
  titre: "TP 3 — Routage statique et dynamique",
  matiere: "Réseaux — Architecture des réseaux IP",
  auteurs: ("Prénom Nom", "Prénom2 Nom2"),
  date: datetime.today(),
  compact: true,   // mode compte rendu : pas de saut de page avant chaque partie
  toc: false,
)

#entete-tp(
  titre: "Routage statique et dynamique (OSPF)",
  numero: 3,
  matiere: "Réseaux — Architecture des réseaux IP",
  formation: "ENSISA — Informatique et Réseaux, 1re année",
  auteurs: ("Prénom Nom", "Prénom2 Nom2"),
  groupe: "TP2",
  encadrants: ("M. Enseignant",),
  date: datetime.today(),
)

= Objectifs

L'objectif de ce TP est de configurer le routage entre trois sous-réseaux, d'abord avec des routes statiques, puis avec le protocole OSPF, et de comparer les deux approches.

#info-box(title: "Matériel utilisé", type: "info")[
  - 3 routeurs Cisco 2901, 2 commutateurs, 4 postes Linux
  - Câbles console et Ethernet droits
]

= Topologie et plan d'adressage

#figure(
  table(
    columns: 4,
    [Équipement], [Interface], [Adresse IP], [Réseau],
    [R1], [G0/0], [192.168.1.1/24], [LAN A],
    [R1], [G0/1], [10.0.12.1/30], [Lien R1–R2],
    [R2], [G0/1], [10.0.12.2/30], [Lien R1–R2],
    [R2], [G0/0], [192.168.2.1/24], [LAN B],
  ),
  caption: [Plan d'adressage],
) <tab-adressage>

#capture-a-faire("schéma de la topologie (Packet Tracer)", hauteur: 3.5cm)

= Routage statique

#question[Quelle commande permet d'afficher la table de routage d'un routeur Cisco ?]
#reponse[
  La commande `show ip route` affiche la table de routage. Les routes statiques sont repérées par la lettre `S`, les réseaux directement connectés par `C`.
]

#question[Configurer une route statique sur R1 vers le LAN B.]
#reponse[
  On indique le réseau de destination, son masque et l'adresse du prochain saut (voir @tab-adressage) :

  #fichier("R1 — configuration")[
    ```
    R1(config)# ip route 192.168.2.0 255.255.255.0 10.0.12.2
    R1(config)# end
    R1# copy running-config startup-config
    ```
  ]
]

#question[Vérifier la connectivité depuis un poste du LAN A.]
#reponse[
  ```terminal
  $ ping -c 3 192.168.2.10
  PING 192.168.2.10 (192.168.2.10) 56(84) bytes of data.
  64 bytes from 192.168.2.10: icmp_seq=1 ttl=62 time=1.12 ms
  64 bytes from 192.168.2.10: icmp_seq=2 ttl=62 time=0.98 ms
  64 bytes from 192.168.2.10: icmp_seq=3 ttl=62 time=1.04 ms
  ```
  Le TTL de 62 confirme que les paquets traversent bien deux routeurs.
]

= Routage dynamique avec OSPF

#etape("Activer OSPF sur chaque routeur")[
  ```
  router ospf 1
   network 192.168.1.0 0.0.0.255 area 0
   network 10.0.12.0 0.0.0.3 area 0
  ```
]

#etape("Observer l'établissement des adjacences")[
  La commande `show ip ospf neighbor` doit afficher l'état `FULL` pour chaque voisin.
]

#question(numero: "4.a")[Quel est le coût OSPF d'un lien à 100 Mbit/s ?]
#reponse[
  Le coût est calculé à partir de la bande passante de référence :
  $ "coût" = "bande passante de référence" / "bande passante du lien" = 10^8 / 10^8 = 1 $
]

#info-box(title: "Attention", type: "warning")[
  Avec la bande passante de référence par défaut (100 Mbit/s), un lien à 1 Gbit/s a aussi un coût de 1. Il faut l'ajuster avec `auto-cost reference-bandwidth`.
]

= Conclusion

#resultat(titre: "Bilan du TP")[
  Le routage statique est simple mais ne s'adapte pas aux pannes ; OSPF converge automatiquement en quelques secondes après la coupure d'un lien.
]
