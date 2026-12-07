# PhytoGuard IPM 🌱
**Offline-First AI Plant Health Surveillance & Integrated Pest Management (IPM) System**

PhytoGuard IPM is a cross-platform mobile application built with **Flutter** and **TensorFlow Lite** to empower researchers, agronomists, and growers with on-device foliar disease diagnostics, microclimate risk assessment, and eco-first Integrated Pest Management (IPM) protocols.

---

## 📱 Application Preview

| Home & Microclimate Alert | AI Foliar Disease Scanner |
| :---: | :---: |
| <img src="home.jpg" width="260"/> | <img src="diagnose_cultural.jpg" width="260"/> |

| Biological Control Protocol | Chemical Control (Last Resort) | Offline Field Logbook |
| :---: | :---: | :---: |
| <img src="ipm_biological.jpg" width="220"/> | <img src="ipm_chemical.jpg" width="220"/> | <img src="logbook.jpg" width="220"/> |

---

## 🎯 Alignment with Sustainable Plant Health
Modern crop protection prioritizes reducing synthetic pesticide dependency through **Integrated Pest Management (IPM)**. PhytoGuard IPM bridges biotechnology/plant pathology expertise with mobile machine learning:
* **On-Device AI Foliar Diagnostics:** Classifies crop leaf pathogens (e.g., *Xanthomonas campestris pv. vesicatoria*) directly offline using a custom-trained **TensorFlow Lite (`.tflite`)** model with confidence thresholding.
* **3-Tier IPM Decision Support:** Structured management protocols prioritizing **1. Cultural Control** and **2. Biological Antagonists** (e.g., bacteriophages, *Bacillus pumilus*) before recommending **3. Chemical Control** only when Economic Threshold Levels (ETL) are exceeded.
* **Epidemiological Microclimate Monitoring:** Evaluates ambient temperature (`°C`) and relative humidity (`% RH`) to forecast foliar pathogen risk.
* **Offline Field Logbook (Hive DB):** Stores timestamped diagnostic records, confidence scores, and field notes locally for low-connectivity agricultural environments.

---

## 🛠️ Tech Stack & Architecture
* **Framework:** Flutter (Material 3 UI) & Dart
* **Machine Learning:** `tflite_flutter` & `image` (Model trained via Google Colab — see `phytoguard_ipm.ipynb`)
* **State Management:** `Provider` (`ChangeNotifier`)
* **Local Persistence:** `Hive` & `hive_flutter` (NoSQL offline storage)
* **Location & Sharing:** `geolocator`, `image_picker`, `share_plus`

---

## 🚀 Getting Started
```bash
git clone https://github.com/muhmmadFaheem/PhytoGuard_IPM.git
cd PhytoGuard_IPM
flutter pub get
flutter run
```

---

## 👨‍💻 Author
**Muhammad Faheem**  
B.Sc. Biotechnology | Flutter & Applied AI Developer
