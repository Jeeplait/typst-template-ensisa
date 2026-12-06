// Exemple : rapport de projet (page de couverture, résumé, sommaire, annexes)
// Compilation (depuis la racine du dépôt) :
//   typst compile --root . --font-path fonts examples/exemple-rapport-projet.typ

#import "../template/template-ensisa.typ": *

#page-couverture(
  type-document: "Rapport de projet",
  matiere: "Projet de semestre — Systèmes embarqués",
  titre: "Station météo connectée basée sur ESP32",
  sous-titre: "Acquisition, transmission MQTT et visualisation des données",
  auteurs: ("Prénom Nom", "Prénom2 Nom2", "Prénom3 Nom3"),
  groupe: "B",
  encadrants: ("Mme Encadrante",),
  formation: "ENSISA — Informatique et Réseaux, 2e année",
  annee-universitaire: "2026-2027",
  date: "Janvier 2027",
  style: "classique",   // "moderne", "classique" ou "minimaliste"
)

#show: rapport.with(
  titre: "Station météo connectée",
  auteurs: ("Prénom Nom", "Prénom2 Nom2", "Prénom3 Nom3"),
  date: datetime.today(),
  resume: [
    Ce rapport présente la conception d'une station météo connectée autour d'un microcontrôleur ESP32. Les mesures de température, d'humidité et de pression sont publiées via MQTT puis stockées dans une base de séries temporelles et affichées dans un tableau de bord.
  ],
  mots-cles: "ESP32, MQTT, IoT, InfluxDB, Grafana",
  bibliographie: bibliography("refs.yml"),
)

= Introduction

== Contexte

L'Internet des objets permet de collecter des mesures physiques à faible coût @espressif-esp32. Ce projet vise à concevoir une chaîne complète, du capteur jusqu'à la visualisation.

#info-box(title: "Objectifs du projet", type: "info")[
  + Mesurer température, humidité et pression toutes les 30 s
  + Transmettre les mesures en Wi-Fi via le protocole MQTT @mqtt-spec
  + Stocker et afficher l'historique sur un tableau de bord
]

== Cahier des charges

#figure(
  table(
    columns: (auto, 1fr, auto),
    [Exigence], [Description], [Priorité],
    [EF1], [Mesure toutes les 30 s], [Haute],
    [EF2], [Autonomie de 7 jours sur batterie], [Moyenne],
    [EF3], [Alerte si température > 35 °C], [Basse],
  ),
  caption: [Exigences fonctionnelles],
)

= Conception

== Architecture

#capture-a-faire("schéma d'architecture capteur → broker → base → dashboard")

== Consommation énergétique

L'ESP32 passe en sommeil profond entre deux mesures. Le courant moyen vaut :

$ I_"moy" = (I_"actif" dot t_"actif" + I_"veille" dot t_"veille") / (t_"actif" + t_"veille") $ <eq-courant>

Avec $I_"actif" = 120 "mA"$ pendant 2 s et $I_"veille" = 10 mu"A"$ pendant 28 s, l'@eq-courant donne environ 8 mA.

= Réalisation

== Firmware

#figure(
  fichier("src/main.cpp")[
    ```cpp
    void loop() {
      float t = bme.readTemperature();
      client.publish("meteo/temperature", String(t).c_str());
      esp_deep_sleep(28 * 1000000ULL);
    }
    ```
  ],
  caption: [Boucle principale du firmware],
)

== Déploiement du serveur

```terminal
$ docker compose up -d
[+] Running 3/3
 ✔ Container mosquitto  Started
 ✔ Container influxdb   Started
 ✔ Container grafana    Started
```

#info-box(title: "Astuce", type: "astuce")[
  Utiliser `mosquitto_sub -t 'meteo/#' -v` pour vérifier que les messages arrivent bien au broker.
]

= Conclusion

#resultat[
  La station fonctionne de bout en bout ; l'autonomie mesurée est de 9 jours, au-delà de l'exigence EF2.
]

#show: annexes

= Schéma électrique

#capture-a-faire("schéma KiCad", hauteur: 8cm)

= Fichier docker-compose

#fichier("docker-compose.yml")[
  ```yaml
  services:
    mosquitto:
      image: eclipse-mosquitto:2
      ports: ["1883:1883"]
    influxdb:
      image: influxdb:2
    grafana:
      image: grafana/grafana
      ports: ["3000:3000"]
  ```
]
