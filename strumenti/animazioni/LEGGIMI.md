# Come si rifanno le animazioni

I fotogrammi in `kettlebell/resources/figure` nascono qui, da un corpo umano 3D messo in posa da codice.

| File | Cosa fa |
|---|---|
| `corpo.py` | corpo e scheletro MakeHuman, messa in posa con pelle che si deforma |
| `scena.py` | vestiti, kettlebell, luci e resa con Blender |
| `mosse.py` | traduce pochi valori (anca, busto, braccia, piedi) in una posa completa |
| `es.py` | **i 23 esercizi**: fotogrammi chiave, durate, inquadratura |
| `resa.py` | produce le immagini: `python3 resa.py tutti` oppure `python3 resa.py SWING,GOBLET` |
| `impacchetta.py` | le porta nell'app: `python3 impacchetta.py ../../kettlebell` |

Serve Python 3.13 con `pip install bpy scipy pillow numpy` e una copia di [MakeHuman](https://github.com/makehumancommunity/makehuman): il percorso si imposta con la variabile `MAKEHUMAN`. Le immagini finiscono in `out`, o nella cartella indicata da `OUT`.

Il modello del corpo MakeHuman è di pubblico dominio (CC0).
