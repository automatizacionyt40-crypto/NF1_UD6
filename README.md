# NF1.UD6 – Gestió i automatització de servidors amb scripting en Bash

**EverPia Consulting – Sistemes Bàsics Consultoria**
Autor: Tècnic júnior d'EverPia Consulting · Data: 16/12/2026

## Descripció de l'activitat

Els clients d'EverPia Consulting no tenen equip d'infraestructura propi. Fins ara moltes tasques del dia a dia (comprovacions, altes d'usuaris, còpies de seguretat, neteja de fitxers temporals...) es feien a mà. Això consumia temps i provocava errors.

En aquesta activitat s'automatitzen aquestes tasques amb scripts en Bash. Es treballa en dues fases:

| Fase | Bloc | Scripts |
|------|------|---------|
| Aprenentatge | Bloc 1 – Scripts bàsics i control de flux | `check_root.sh`, `check_space.sh` |
| Aprenentatge | Bloc 2 – Gestió d'usuaris i grups | `crea_usuari.sh`, `alta_massiva.sh` |
| Casos reals | Bloc 3 – Automatització i manteniment | `backup_servidor.sh`, `manteniment_sistema.sh` |

Tots els scripts s'han escrit amb `nano` i s'han provat en una màquina virtual **Zorin OS 18.1** (VirtualBox). Zorin està basada en Ubuntu, així que funcionen igual a Ubuntu Server. Les evidències (captures de cada pas) són a la [documentació](docs/documentacio.md).

![Execució de crea_usuari.sh al servidor](docs/img/06_execucio_crea_usuari.png)

## Estructura del repositori

```
NF1_UD6/
├── README.md                    ← aquest fitxer
├── scripts/                     ← scripts desenvolupats
│   ├── check_root.sh            (Exercici 1.1)
│   ├── check_space.sh           (Exercici 1.2)
│   ├── crea_usuari.sh           (Exercici 2.1)
│   ├── alta_massiva.sh          (Exercici 2.2)
│   ├── usuaris.txt              (fitxer d'exemple per a l'alta massiva)
│   ├── usuaris_prova.txt        (fitxer amb casos especials: usuari existent i línia errònia)
│   ├── backup_servidor.sh       (Exercici 3.1)
│   └── manteniment_sistema.sh   (Exercici 3.2)
└── docs/
    ├── documentacio.md          ← descripció de cada script i evidències d'execució
    └── img/                     ← captures de pantalla del servidor
```

## Requisits

- Distribució Linux basada en Debian/Ubuntu (Ubuntu Server, Zorin OS...).
- Bash 4 o superior.
- Permisos de `sudo` per als scripts que gestionen usuaris, còpies o manteniment.
- Servei `cron` actiu per a la planificació (`systemctl is-active cron`).

## Instal·lació

```bash
git clone <url-del-repositori> NF1_UD6
cd NF1_UD6/scripts
chmod +x *.sh
```

## Instruccions d'ús

| Script | Ús | Cal root? | Codis de retorn |
|--------|----|-----------|-----------------|
| `check_root.sh` | `./check_root.sh` | Sí (ho comprova) | 0 root · 1 no root |
| `check_space.sh` | `./check_space.sh <directori>` | No | 0 correcte · 1 sense argument · 2 el directori no existeix |
| `crea_usuari.sh` | `sudo ./crea_usuari.sh <usuari> <contrasenya>` | Sí | 0 creat · 1 no root · 2 arguments incorrectes · 3 ja existeix · 4 error en crear |
| `alta_massiva.sh` | `sudo ./alta_massiva.sh <fitxer>` | Sí | 0 processat · 1 no root · 2 sense argument · 3 el fitxer no existeix |
| `backup_servidor.sh` | `sudo ./backup_servidor.sh <origen> <destí>` | Per copiar `/etc` | 0 correcte · 1 arguments · 2 l'origen no existeix · 3 no es pot crear el destí · 4 error de `tar` |
| `manteniment_sistema.sh` | `sudo ./manteniment_sistema.sh` | Sí | 0 correcte · 1 no root |

### Exemples ràpids

```bash
# Bloc 1
sudo ./check_root.sh
./check_space.sh /home

# Bloc 2
sudo ./crea_usuari.sh jordi Jt7#kWq92z
sudo ./alta_massiva.sh usuaris.txt        # format de cada línia: nom_usuari:contrasenya

# Bloc 3
sudo ./backup_servidor.sh /etc /var/backups
sudo ./manteniment_sistema.sh
sudo tail /var/log/manteniment_sox.log
```

### Planificació del manteniment amb cron

S'instal·la l'script en una ruta del sistema i s'afegeix al crontab de root:

```bash
sudo install -m 755 scripts/manteniment_sistema.sh /usr/local/sbin/manteniment_sistema.sh
sudo crontab -e
```

Línia que cal afegir (cada diumenge a les 02:00 h):

```
0 2 * * 0 /usr/local/sbin/manteniment_sistema.sh
```

Comprovació: `sudo crontab -l` i `systemctl status cron`.

## Bones pràctiques aplicades

- Tots els scripts comencen amb el shebang `#!/bin/bash` i tenen una capçalera amb nom, descripció, autoria, data, ús i codis de retorn.
- Variables en minúscula i *snake_case* (`nom_usuari`, `directori_desti`, `fitxer_log`...).
- Les variables sempre van entre cometes (`"$1"`) perquè funcionin amb rutes amb espais.
- Validació de paràmetres i privilegis abans de fer qualsevol acció.
- Codis de retorn diferents per a cada tipus d'error.
- Comentaris en català que expliquen cada bloc.

## Documentació

La descripció detallada de cada script, amb les captures de la creació amb `nano` i de totes les execucions, és a [docs/documentacio.md](docs/documentacio.md).

## Material de suport

- C. Alonso. *Guia per a la creació d'scripts*. <https://github.com/carlesalonso/IntroScripting>
- A. Ahmed. *bash guide*. <https://github.com/Idnan/bash-guide>
- D. Dovhan. *bash handbook*. <https://github.com/denysdovhan/bash-handbook>
