# P29 – Deriva datelor în detecția intruziunilor

**Cyber Security Simulation and Visualization Tools (CSSVT)** · Master CSML, Universitatea Ovidius Constanța
**Autor:** DRAGAN Alexandru-Catalin · dragan.catalin@365.univ-ovidius.ro

Experiment care arată cum scade performanța unui model de detecție a intruziunilor antrenat pe o perioadă
când este testat pe perioadele următoare, cum se detectează deriva și cum se corectează prin reantrenare.

## Funcționalități

| # | Funcționalitate | Implementare | Figura |
|---|---|---|---|
| 1 | Împărțire temporală a datelor (nu aleatoare) | antrenare pe primele N ferestre, test pe fiecare fereastră ulterioară; comparație cu `train_test_split` aleator | `01_f1_static.png` |
| 2 | Curba F1 pe ferestre de timp | F1, precision, recall pe fiecare lună + metrica **AUT** (Pendlebury et al.) | `01_f1_static.png` |
| 3 | Detectori de drift | **testul KS** pe fiecare caracteristică (fără etichete); **ADWIN**, **Page-Hinkley** pe erori și **KSWIN** pe scorul de atac (`river`) | `02_ks_heatmap.png`, `03_detectori_flux.png` |
| 4 | Reantrenare declanșată de drift vs model static | simulare prequential: static / reantrenare la drift (KS sau ADWIN) / reantrenare periodică | `04_static_vs_drift.png` |

## Date

**Kyoto 2006+** – trafic de honeypot colectat la Universitatea Kyoto, fișiere zilnice `YYYYMMDD.txt`
(24 de coloane separate prin tab). Se descarcă de pe `http://www.takakura.com/Kyoto_data/`.

- Eticheta: `1` normal, `-1` atac cunoscut, `-2` atac necunoscut → `attack = label < 0`.
- Coloanele `ids_detection`, `malware_detection`, `ashula_detection`, IP-urile și portul sursă sunt eliminate
  (alertele altor detectoare ar „scurge” eticheta în model).
- Timestamp-urile setului sunt istorice (2006–2015), deci nu corespund datei rulării.

Fără date descărcate, notebook-ul rulează în modul `demo` (date sintetice cu drift graduat și schimbare de tactică).

## Rulare

### Pe ubuntu-tools (laboratorul CSSVT)
```bash
# NIC2 (NAT) conectat
git clone https://github.com/draganalexandru04-cloud/p29-drift-ids.git ~/p29-drift-ids
bash ~/p29-drift-ids/setup_ubuntu_tools.sh
# notebook-ul descarcă arhivele Kyoto în ~/p29/data (NIC2 conectat), apoi deconectează NIC2
source ~/csml-venv/bin/activate
cd ~/p29-drift-ids && jupyter lab
```
În notebook: `MODE = "kyoto"` în celula de configurare, apoi **Run All**.

### În Google Colab
1. Încarcă `P29_Deriva_datelor_IDS.ipynb` în Colab.
2. **Runtime → Run all**. Cu `MODE = "kyoto"` și `DOWNLOAD = True` (implicit), notebook-ul descarcă singur
   cele 12 arhive lunare pentru `KYOTO_YEAR = 2008` (~1 GB) de pe
   `http://www.takakura.com/Kyoto_data/new_data201704/<an>/<an><luna>.zip`.
3. Pentru un test rapid fără descărcare: `MODE = "demo"`.

### Parametri principali
| Parametru | Implicit | Rol |
|---|---|---|
| `WINDOW` | `"M"` | fereastra de timp (lună / săptămână) |
| `TRAIN_WINDOWS` | 3 | câte ferestre de la început sunt de antrenare |
| `KYOTO_YEAR`, `KYOTO_MONTHS` | 2008, 1–12 | ce perioadă se descarcă |
| `SAMPLE_PER_DAY` | 2000 | eșantion de conexiuni pe zi (memorie) |
| `KS_ALPHA`, `KS_MIN_STAT`, `KS_FRACTION` | 0.01, 0.1, 0.3 | regula de drift KS |
| `RETRAIN_LAST_K` | 2 | pe câte ferestre recente se reantrenează |

Rezultatele (figuri + `rezumat.csv`) se salvează în `p29_out/`.

## Rezultate pe datele demo

| Strategie | AUT(F1) | F1 mediu | F1 minim | Reantrenări |
|---|---|---|---|---|
| Model static | 0.672 | 0.671 | 0.256 | 0 |
| Reantrenare la drift | 0.937 | 0.939 | 0.828 | 7 |
| Reantrenare periodică | 0.946 | 0.947 | 0.903 | 15 |

## Comparația cu proiectele similare

| Proiect | Ce face | Ce am preluat | Ce am adăugat |
|---|---|---|---|
| [s2labres/tesseract-ml-release](https://github.com/s2labres/tesseract-ml-release) | evaluare temporală fără bias, metrica AUT, grafice de degradare | împărțirea temporală, metrica AUT | aplicare pe trafic de rețea (Kyoto 2006+) în loc de malware Android |
| [online-ml/river](https://github.com/online-ml/river) | ML online, detectori ADWIN, Page-Hinkley, KSWIN | detectorii, folosiți ca bibliotecă | comparația celor trei detectori pe același flux și legarea lor de o decizie de reantrenare |
| [evidentlyai/evidently](https://github.com/evidentlyai/evidently) | rapoarte de data drift între două perioade | ideea testului KS pe fiecare caracteristică | heatmap KS pe toate ferestrele, nu doar două perioade |

**Contribuție proprie:** pipeline-ul complet care combină un detector fără etichete (KS) cu unul pe erori (ADWIN)
pentru a declanșa reantrenarea, comparat cu modelul static și cu reantrenarea periodică (cost vs. performanță).

## Referințe
1. Pendlebury, F., Pierazzi, F., Jordaney, R., et al., „TESSERACT: Eliminating Experimental Bias in Malware Classification across Space and Time”, arXiv:1807.07838, 2018.
2. Lu, J., Liu, A., Dong, F., et al., „Learning under Concept Drift: A Review”, IEEE TKDE, 2018. DOI: 10.1109/TKDE.2018.2876857.
3. Gupta, R., Liu, S., Zhang, R., et al., „Generative Active Adaptation for Drifting and Imbalanced Network Intrusion Detection”, arXiv:2503.03022, 2025.
4. Montiel, J., Halford, M., Mastelini, S. M., et al., „River: machine learning for streaming data in Python”, arXiv:2012.04740, 2020.

## Structura
```
P29_Deriva_datelor_IDS.ipynb   notebook-ul principal (Colab + Jupyter local)
requirements.txt               dependențe
setup_ubuntu_tools.sh          instalare pe mașina ubuntu-tools
marker.py                      markerul de identificare cerut în barem (rulează pe gazdă)
figuri_demo/                   figurile generate în modul demo
```
