# Flood mapping and risk in Emilia-Romagna with Sentinel-1 SAR

<p align="center">
  <img src="docs/media/flood_hero.gif" width="520" alt="Sentinel-1 radar before and after the October 2024 flood, the SAR flood mask and the final risk map"/>
</p>

<p align="center"><sub>October 2024 event. Calm water reflects the radar pulse away from the satellite, so flooded fields turn dark in the post-event VV image; several SAR indicators confirm them (cyan), and the flood hazard is combined with the vulnerability of the territory (yellow to red).</sub></p>

![Python](https://img.shields.io/badge/Python-3.10-3776AB?logo=python&logoColor=white)
![Earth Engine](https://img.shields.io/badge/Google_Earth_Engine-4285F4?logo=google&logoColor=white)
![Sentinel-1](https://img.shields.io/badge/Sentinel--1-SAR-1E88E5)
![Sentinel-2](https://img.shields.io/badge/Sentinel--2-optical-2E7D32)
![License](https://img.shields.io/badge/license-Apache--2.0-blue)

A Google Earth Engine workflow that maps the areas flooded by the **September and October 2024 events in Emilia-Romagna**
and turns them into a risk map. **Sentinel-1 radar** is the main source, because it sees through the clouds that cover
a flood. **Sentinel-2 optical** imagery is used as independent evidence. Terrain, rivers, land cover and population
then decide where the same flood signal matters more.

## 🛰️ How it works

```mermaid
flowchart LR
    S1["Sentinel-1 VV/VH<br/>pre and post event"] --> D["ΔVV change, Otsu threshold<br/>ratio and VH tests"] --> C["SAR confidence<br/>(votes of the indicators)"] --> M["flood mask<br/>minus permanent water,<br/>steep slopes, specks"]
    S2["Sentinel-2 SR<br/>cloud-masked"] --> W["MNDWI / NDWI<br/>new water"] --> V["SAR-optical<br/>agreement"]
    M --> V
    M --> H["flood hazard"]
    AUX["Copernicus DEM, HydroSHEDS rivers,<br/>JRC water, ESA WorldCover, GHSL population"] --> U["vulnerability"]
    H --> R["risk = hazard x vulnerability"]
    U --> R
```

- **SAR flood mapping.** Speckle-filtered pre- and post-event composites of Sentinel-1; the drop in VV backscatter (ΔVV) is
  thresholded with **Otsu's method**, and further indicators (VV ratio, low post-event VV, VH change) vote into a
  confidence map. Permanent water (JRC), slopes above 5° and tiny clusters are removed.
- **Optical cross-check.** Cloud-masked Sentinel-2 composites, MNDWI/NDWI water before and after, new water only.
- **Risk.** The SAR flood becomes a hazard class; vulnerability comes from low elevation, slope, distance to the
  rivers, historical water presence and land cover; population is added as a socio-economic factor.
- **One switch for two events.** `MONTH = "sept"` or `"oct"` changes area, dates and all the parameters.

## 📊 Results, re-run in December 2026

The notebook was executed again from start to end, headless, for both events ([`scripts/run_events.sh`](scripts/run_events.sh)).

<p align="center">
  <img src="docs/media/two_events.jpg" width="900" alt="For both events: Sentinel-1 after the flood, the SAR flood mask and the risk classes"/>
</p>

| | September 2024, Lugo - Bagnacavallo - Traversara | October 2024, Bologna - Pianoro |
|---|---|---|
| Otsu threshold on ΔVV | -2.37 dB | -7.24 dB |
| Flooded area from SAR | **44.6 km²** | **49.1 km²** |
| New water seen by Sentinel-2 | 6.8 km² | 9.1 km² |
| SAR-optical agreement (IoU) | 0.04 | 0.21 |
| Area at high risk | 10.3 km² | 28.3 km² |
| Area at medium risk | 36.5 km² | 23.6 km² |

- **The two floods have a similar extent, but a different risk.** In October almost three times more area falls in the
  high-risk class, because the flooded zones are closer to rivers and to built-up, populated land.
- **The optical check agrees only partly**, and this is expected rather than a failure: after the events only 66-72 %
  of the Sentinel-2 pixels were cloud-free, and the closest clear images come days after the flood peak, when part of
  the water had drained. This is exactly why the workflow relies on radar.
- **Every SAR flood pixel is supported by at least two indicators** (44.58 of 44.63 km² in September, all of it in
  October), so the mask is not driven by a single threshold.

## 🗂️ Repository layout

```
flood_analysis.ipynb     the whole workflow, with the figures and tables of both events
utils/config.py          events, dates, areas of interest, SAR / optical / risk parameters
utils/utils_setup.py     data loading, visualisation, area statistics, exports
utils/utils_SAR.py       Sentinel-1 pipeline: composites, ΔVV, Otsu, indicators, confidence, cleaning
utils/utils_optical.py   Sentinel-2 pipeline: cloud mask, water indices, new water, agreement with SAR
utils/utils_final.py     hazard, vulnerability, risk, land-cover exposure, population
scripts/run_events.sh    headless run of both events
outputs/tables/          dataset availability table
```

## ▶️ Run it

```bash
./install.sh                         # venv + requirements
source .venv/bin/activate
earthengine authenticate             # once
export EE_PROJECT=<your-cloud-project-registered-for-earth-engine>
jupyter notebook flood_analysis.ipynb        # interactive maps; MONTH = "sept" or "oct"
./scripts/run_events.sh                      # or both events headless -> executed_sept.ipynb, executed_oct.ipynb
```

## 👥 My contribution

Two-person project. I worked across the whole workflow: dataset setup, the SAR and optical pipelines, the risk
model and the socio-economic (population) layer, and the refactoring of the code into the `utils` modules. This
repository is a curated copy of the team repository; the configurable Earth Engine project, the headless run script
and the re-run results are new.

## 🙏 Credits

- **Federico Urbini**, **Daniele Petrini**.
- Data: Copernicus Sentinel-1 and Sentinel-2 (ESA), Copernicus DEM, JRC Global Surface Water, ESA WorldCover,
  HydroSHEDS, GHSL population, all through Google Earth Engine.
- Background reading for the Sentinel-1 preprocessing (speckle filtering, terrain): Mullissa et al., *Sentinel-1 SAR
  Backscatter Analysis Ready Data Preparation in Google Earth Engine*, Remote Sensing 13 (10), 2021.
- Apache-2.0 licence, as the original repository.
