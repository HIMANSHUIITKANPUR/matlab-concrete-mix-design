# Concrete Mix Design Calculator (MATLAB) — IS 10262 Inspired (Educational)

This repository contains a **MATLAB** script that performs a *simplified* concrete mix design inspired by **IS 10262:2019** and **IS 456:2000**.  
It is designed for **learning and portfolio** use. Always verify final proportions against the codes and project specifications.

> ⚠️ **Disclaimer**: Educational tool. Not a substitute for professional design or code compliance.

---

## Features
- Target mean strength calculation (k = 1.65, default SD = 5 MPa).
- Durability checks for **w/c max** and **minimum cement** as per typical IS 456 limits.
- Water content estimation adjusted for **aggregate size**, **slump**, and **superplasticizer** usage.
- Absolute volume method to compute **cement, water, fine & coarse aggregate** per m³.
- Moisture and absorption corrections for **batching water** and **delivered aggregate mass**.
- Clean **summary printout** and a **`result` struct** in MATLAB workspace.

---

## Files
- `concrete_mix_design.m` — MATLAB script with:
  - A demo input block
  - The core function `mix_design(params)`
  - Helper functions and a pretty printer

---

## Quick Start
1. Open `concrete_mix_design.m` in MATLAB.
2. Edit the `params` in the **DEMO** section (grade, slump, exposure, etc.).
3. Run the script:
   ```matlab
   result = concrete_mix_design;
   ```
4. Read the printed summary and explore the `result` struct.

---

## Example (M25, 20 mm, slump 100 mm, Moderate exposure, SP = 15%)
Change the DEMO section to:
```matlab
params.grade_fck           = 25;
params.sd                  = 5;
params.max_agg_mm          = 20;
params.slump_mm            = 100;
params.exposure            = "Moderate";
params.use_sp              = true;
params.sp_water_reduce     = 0.15;
params.target_wc           = 0.50;
params.air_content_frac    = 0.02;
params.SG.cement           = 3.15;
params.SG.fineAgg          = 2.65;
params.SG.coarseAgg        = 2.70;
params.moisture.fineAgg    = 0.02;
params.moisture.coarseAgg  = 0.005;
params.absorption.fineAgg  = 0.01;
params.absorption.coarseAgg= 0.005;
params.fine_frac_of_total_agg = 0.35;
result = mix_design(params)
```

---

## Notes & Assumptions
- Base water content for 20 mm aggregate = **186 kg/m³** at 25–50 mm slump (typical).
- Slump adjustment: **+3% per 25 mm** above 50 mm (capped at +20%).  
- Superplasticizer water reduction: user input (0–30%).  
- Entrapped air: **~2%** for 20 mm aggregate.
- Durability limits table (approximate from IS 456):
  - Mild: w/c ≤ 0.60, cement ≥ 300 kg/m³  
  - Moderate: w/c ≤ 0.50, cement ≥ 300 kg/m³  
  - Severe: w/c ≤ 0.45, cement ≥ 320 kg/m³  
  - VerySevere: w/c ≤ 0.45, cement ≥ 340 kg/m³  
  - Extreme: w/c ≤ 0.40, cement ≥ 360 kg/m³

---

## License
MIT — feel free to use with attribution.