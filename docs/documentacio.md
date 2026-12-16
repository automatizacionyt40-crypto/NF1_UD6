# Documentació tècnica – NF1.UD6 Scripting en Bash

**Client:** Sistemes Bàsics Consultoria · **Proveïdor:** EverPia Consulting
**Autor:** Tècnic júnior d'EverPia Consulting · **Data:** 16/12/2026
**Servidor de proves:** Zorin OS 18.1 (basat en Ubuntu) a VirtualBox · usuari `usuari` amb permisos de `sudo` · GNU Bash 5.2

Aquest document descriu cada script i inclou les **evidències** (captures de pantalla) de com s'ha creat amb l'editor `nano` i de com s'ha executat al servidor. Després de cada execució es mostra el codi de retorn amb `echo "Codi de retorn: $?"`.

---

## Índex

0. [Preparació de l'entorn](#0-preparació-de-lentorn)
1. [Exercici 1.1 – check_root.sh](#exercici-11--check_rootsh)
2. [Exercici 1.2 – check_space.sh](#exercici-12--check_spacesh)
3. [Exercici 2.1 – crea_usuari.sh](#exercici-21--crea_usuarish)
4. [Exercici 2.2 – alta_massiva.sh](#exercici-22--alta_massivash)
5. [Exercici 3.1 – backup_servidor.sh](#exercici-31--backup_servidorsh)
6. [Exercici 3.2 – manteniment_sistema.sh](#exercici-32--manteniment_sistemash)
7. [Conclusions](#conclusions)

---

## 0. Preparació de l'entorn

Es crea la carpeta de treball `~/NF1_UD6/scripts` i es comprova el sistema, l'usuari i la versió de Bash.

![Preparació de l'entorn](img/00_preparacio_entorn.png)

---

## Exercici 1.1 – check_root.sh

**Objectiu:** comprovar si qui executa l'script té privilegis de superusuari.

**Funcionament:**

1. Obté l'UID de l'usuari amb `$(id -u)` i el compara amb `0` (root).
2. Si no és root, mostra *"Error: Aquest script requereix privilegis de superusuari."* i surt amb el codi **1**.
3. Si és root, mostra l'usuari actual (`whoami`) i el directori de treball (`$PWD`), i surt amb el codi **0**.

**Creació de l'script amb nano:**

![check_root.sh a nano](img/01_nano_check_root.png)

**Execució:** sense privilegis retorna el codi 1. Amb `sudo` mostra l'usuari `root` i el directori de treball, i retorna el codi 0.

![Execució de check_root.sh](img/02_execucio_check_root.png)

---

## Exercici 1.2 – check_space.sh

**Objectiu:** rebre la ruta d'un directori i mostrar quant ocupa.

**Funcionament:**

1. `$#` comprova si s'ha passat un argument. Si no, mostra *"Error: Cal indicar un directori."* i surt amb el codi **1**.
2. `-d` comprova si l'argument és un directori existent. Si no, mostra *"Error: El directori indicat no existeix."* i surt amb el codi **2**.
3. Calcula l'espai amb `du -sh "$directori"`. Amb `cut -f1` es queda només la mida, mostra el missatge i surt amb el codi **0**.

> `du -sh` dona la mida en format llegible (K, M, G). Per això el valor surt com `85M` o `15M`, seguit de "bytes", tal com demana l'enunciat.

**Creació de l'script amb nano:**

![check_space.sh a nano (inici)](img/03_nano_check_space.png)
![check_space.sh a nano (final)](img/03b_nano_check_space_final.png)

**Execució:** es proven els tres casos (sense argument → 1, directori inexistent → 2, directori correcte → 0). Per a `/etc` i `/var/log` es fa servir `sudo` per poder llegir tots els fitxers.

![Execució de check_space.sh](img/04_execucio_check_space.png)

---

## Exercici 2.1 – crea_usuari.sh

**Objectiu:** crear un usuari del sistema amb contrasenya, fent totes les validacions abans.

**Paràmetres:** `$1` nom d'usuari · `$2` contrasenya.

**Funcionament:**

1. Comprova que s'executa com a root. Si no, surt amb el codi **1**.
2. Comprova que hi ha exactament 2 arguments (`$# -ne 2`). Si no, mostra *"Ús: ./crea_usuari.sh <usuari> <contrasenya>"* i surt amb el codi **2**.
3. Comprova si l'usuari ja existeix amb `id "$1" &>/dev/null`. Si existeix, mostra *"L'usuari <usuari> ja existeix al sistema."* i surt amb el codi **3**.
4. Crea l'usuari amb `useradd -m -s /bin/bash` (directori personal i shell Bash).
5. Assigna la contrasenya amb una canonada: `echo "$1:$2" | chpasswd`.
6. Mostra *"Usuari <usuari> creat correctament."* i surt amb el codi **0**. Si `useradd` o `chpasswd` fallen, surt amb el codi **4**.

**Creació de l'script amb nano:**

![crea_usuari.sh a nano (inici)](img/05_nano_crea_usuari.png)
![crea_usuari.sh a nano (final)](img/05b_nano_crea_usuari_final.png)

**Execució:** sense root → 1, falta la contrasenya → 2, creació correcta → 0, l'usuari ja existeix → 3.

![Execució de crea_usuari.sh](img/06_execucio_crea_usuari.png)

**Verificació:** l'usuari `jordi` existeix, té el directori `/home/jordi` i la shell `/bin/bash`, i té la contrasenya xifrada a `/etc/shadow`.

![Verificació de l'usuari creat](img/07_verificacio_crea_usuari.png)

---

## Exercici 2.2 – alta_massiva.sh

**Objectiu:** donar d'alta molts usuaris de cop a partir d'un fitxer amb el format `nom_usuari:contrasenya`.

**Funcionament:**

1. Comprova els privilegis de root (codi **1**), que s'hagi indicat un fitxer (codi **2**) i que el fitxer existeixi (codi **3**).
2. Defineix la funció **`processar_usuari`**, que rep el nom i la contrasenya. Primer comprova que la línia tingui els dos camps, després mira si l'usuari ja existeix i, si no existeix, el crea (`useradd` + `chpasswd`).
3. Llegeix el fitxer línia per línia amb un bucle **`while IFS=':' read -r`**, que separa els dos camps pel caràcter `:` i crida la funció.
4. Al final mostra un **resum** amb el total de línies processades, els usuaris creats, els que ja existien i les línies amb errors.

**Creació de l'script amb nano:**

![alta_massiva.sh a nano (inici)](img/08_nano_alta_massiva.png)
![alta_massiva.sh a nano (mig)](img/08b_nano_alta_massiva_mig.png)
![alta_massiva.sh a nano (final)](img/08c_nano_alta_massiva_final.png)

**Fitxer d'entrada `usuaris.txt`:**

![usuaris.txt a nano](img/09_nano_usuaris_txt.png)

**Execució:** es comproven els errors (sense root → 1, sense fitxer → 2, fitxer inexistent → 3) i després l'alta dels 4 usuaris, amb el resum final.

![Execució de alta_massiva.sh](img/10_execucio_alta_massiva.png)

**Prova amb un usuari existent i una línia mal formada:** el fitxer `usuaris_prova.txt` té un usuari que ja existeix (`jordi`), un de nou (`nuria`) i una línia sense contrasenya. L'script processa les tres línies i ho explica al resum. Al final es comprova a `/etc/passwd` que s'han creat tots els usuaris.

![Casos especials de alta_massiva.sh](img/11_execucio_alta_massiva_casos.png)

---

## Exercici 3.1 – backup_servidor.sh

**Cas del client:** el client vol còpies de seguretat dels directoris de configuració del servidor, i que cada còpia es pugui identificar per la data.

**Paràmetres:** `$1` directori d'origen (p. ex. `/etc`) · `$2` directori de destinació (p. ex. `/var/backups`).

**Funcionament:**

1. Valida que hi hagi 2 arguments (codi **1**) i que el directori d'origen existeixi (codi **2**).
2. Si el directori de destinació no existeix, el crea amb `mkdir -p` (codi **3** si falla).
3. Genera el nom del fitxer amb la data i l'hora:
   ```bash
   data=$(date +%Y%m%d_%H%M%S)
   nom_backup="backup_${data}.tar.gz"
   ```
4. Comprimeix el directori amb `tar -czf`. L'opció `-C` evita guardar rutes absolutes dins del fitxer. Si va bé, mostra la ruta i la mida de la còpia (codi **0**). Si falla, surt amb el codi **4**.

**Creació de l'script amb nano:**

![backup_servidor.sh a nano (inici)](img/12_nano_backup_servidor.png)
![backup_servidor.sh a nano (mig)](img/12_nano_backup_servidor_mig.png)
![backup_servidor.sh a nano (final)](img/12_nano_backup_servidor_final.png)

**Execució:** falta un argument → 1, l'origen no existeix → 2. El destí `/var/backups/ud6` no existia i l'script el crea. Es fan dues còpies (de `/etc` i de la carpeta dels scripts), cadascuna amb la seva data i hora.

![Execució de backup_servidor.sh](img/13_execucio_backup_servidor.png)

**Verificació del contingut de les còpies:**

![Contingut de les còpies](img/14_verificacio_backup.png)

**Restauració:** `sudo tar -xzf /var/backups/ud6/backup_AAAAMMDD_HHMMSS.tar.gz -C /directori/on/restaurar`

---

## Exercici 3.2 – manteniment_sistema.sh

**Cas del client:** el client vol que el servidor es netegi sol cada setmana i que l'avisin si el disc s'omple, sense que ningú hagi d'entrar al servidor.

**Funcionament:**

1. **Fitxer de registre:** la funció `registrar` afegeix (`>>`) cada missatge a `/var/log/manteniment_sox.log`. Cada línia comença amb la data i l'hora en format `YYYY-MM-DD HH:MM:SS` (`date '+%Y-%m-%d %H:%M:%S'`).
2. **Neteja de temporals:** `find /tmp -type f -mtime +7 -delete` esborra els fitxers de `/tmp` de més de 7 dies. També s'hi afegeix `-print` per apuntar al log cada fitxer esborrat.
3. **Control d'espai en disc:** obté el percentatge d'ús de `/` amb `df / --output=pcent`. Si passa del 80 %, escriu al log `[ALERTA] Espai en disc ocupat per sobre del 80% (Ús actual: X%)`.
4. **Planificació:** al final de l'script hi ha, com a comentari, la línia del crontab de root:
   ```bash
   # 0 2 * * 0 /usr/local/sbin/manteniment_sistema.sh
   ```
   *(minut 0, hora 2, qualsevol dia del mes, qualsevol mes, dia de la setmana 0 = diumenge)*

**Creació de l'script amb nano:**

![manteniment_sistema.sh a nano (inici)](img/15_nano_manteniment_sistema.png)
![manteniment_sistema.sh a nano (mig)](img/15_nano_manteniment_sistema_mig.png)
![manteniment_sistema.sh a nano (final)](img/15_nano_manteniment_sistema_final.png)

**Execució i neteja de `/tmp`:** sense root → 1. Es creen dos fitxers amb data de fa 10 dies i un de recent. Després d'executar el manteniment, els dos antics s'han esborrat i el recent es conserva. L'script no mostra res per pantalla, perquè tot va al log.

![Execució de manteniment_sistema.sh](img/16_execucio_manteniment.png)

**Prova de l'alerta de disc:** per comprovar l'alerta, s'omple el disc amb un fitxer temporal de 9 GB (`fallocate`) fins al **88 %**. El manteniment escriu la línia `[ALERTA]` al log. Després s'esborra el fitxer i el disc torna al 48 %.

![Prova de l'alerta d'espai en disc](img/17_prova_alerta_disc.png)

### Planificació amb cron

Es comprova el comentari del final de l'script, s'instal·la l'script a `/usr/local/sbin` i s'obre el crontab de root amb `sudo crontab -e` (amb `nano` com a editor):

![Instal·lació i obertura del crontab](img/18_instal_lacio_cron.png)

S'afegeix la línia al crontab de root:

![Línia afegida al crontab de root](img/19_crontab_root_nano.png)

**Verificació:** la tasca és al crontab de root i el servei `cron` està actiu. També es veuen tots els scripts de l'activitat.

![Verificació del crontab i del servei cron](img/20_crontab_verificacio.png)

---

## Conclusions

- Tots els scripts validen els paràmetres i els privilegis abans de fer res, i tornen un codi de retorn diferent per a cada error. Això permet encadenar-los amb altres scripts o eines de monitoratge.
- Fer les altes amb `alta_massiva.sh` evita errors humans quan s'han de crear molts comptes.
- La còpia amb data i el manteniment setmanal amb cron fan que el client no hagi de fer res manualment. Les còpies queden identificades per data i tot el manteniment queda registrat al log.
- **Millores possibles:** esborrar les còpies antigues (rotació), enviar l'alerta de disc per correu i llegir les contrasenyes d'un fitxer xifrat en lloc de text pla.
