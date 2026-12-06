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
| 3 | Detectori de drift | **testul KS** pe fiecare caracteristică (fără etichete); **ADWIN**, **Page-Hinkley** pe rata zilnică a erorilor și **KSWIN** pe scorul zilnic de atac (`river`) | `02_ks_heatmap.png`, `03_detectori_flux.png` |
| 4 | Reantrenare declanșată de drift vs model static | simulare prequential cu 6 reguli: static, KS, ADWIN, KS+ADWIN, KS sau ADWIN, periodică; comparație cost (reantrenări) vs AUT | `04_static_vs_drift.png`, `05_cost_vs_performanta.png` |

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
   36 de arhive lunare (ianuarie, aprilie, iulie, octombrie din fiecare an 2007–2015) de pe
   `http://www.takakura.com/Kyoto_data/new_data201704/<an>/<an><luna>.zip`.
3. Pentru un test rapid fără descărcare: `MODE = "demo"`.

### Parametri principali
| Parametru | Implicit | Rol |
|---|---|---|
| `WINDOW` | `"Q"` | fereastra de timp (trimestru / lună / an) |
| `TRAIN_WINDOWS` | 4 | câte ferestre de la început sunt de antrenare (anul 2007) |
| `KYOTO_PERIODS` | 2007–2015, lunile 1/4/7/10 | ce luni se descarcă |
| `SAMPLE_PER_DAY`, `DAY_STEP` | 2000, 3 | eșantion de conexiuni pe zi (memorie) |
| `KS_ALPHA`, `KS_MIN_STAT`, `KS_FRACTION` | 0.01, 0.3, 0.3 | regula de drift KS (prag pe mărimea efectului) |
| `ADWIN_DELTA` | 0.05 | sensibilitatea ADWIN pe rata zilnică a erorilor |
| `TRIGGER` | `ks_and_adwin` | regula de reantrenare afișată în figura 4 |
| `RETRAIN_LAST_K` | 4 | pe câte ferestre recente se reantrenează |

Rezultatele (figuri + `rezumat.csv`) se salvează în `p29_out/`.

## Rezultate pe Kyoto 2006+ (antrenare 2007, test 2008–2015, ferestre trimestriale)

| Regulă de reantrenare | Reantrenări | AUT(F1) | F1 minim | AUT câștigat / reantrenare |
|---|---|---|---|---|
| static | 0 | 0.952 | 0.742 | – |
| ks | 6 | 0.973 | 0.580 | 0.0035 |
| adwin | 1 | 0.968 | 0.742 | 0.0160 |
| **ks_and_adwin** | **1** | **0.968** | **0.742** | **0.0160** |
| ks_or_adwin | 6 | 0.973 | 0.580 | 0.0035 |
| periodic | 32 | 0.987 | 0.899 | 0.0011 |

- Modelul static rămâne la F1 ≈ 0.98 până în 2013, apoi scade la 0.74 în 2013Q3 (recall 0.59) și revine abia în 2015.
- Regula **KS + ADWIN** reantrenează o singură dată, după driftul din 2013, și readuce F1 la ≈ 1.0 din 2014Q1;
  câștigul de AUT pe reantrenare e de ~15 ori mai mare decât la reantrenarea periodică.
- Reantrenarea declanșată doar de KS (fără etichete) reacționează și la schimbări în date care nu afectează modelul
  și într-un caz degradează performanța (F1 minim 0.58).
- Limitare: ADWIN pe rata zilnică a erorilor detectează driftul cu aproximativ un trimestru întârziere.

Figurile sunt în `figuri_kyoto/`.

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
figuri_kyoto/                  figurile generate pe Kyoto 2006+ (2007–2015)
```
