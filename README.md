# 🤖 AI-Powered Predictive Maintenance System for Physical AI

An end-to-end **AI-Powered Predictive Maintenance System** that uses **Machine Learning**, **FastAPI**, and **Flutter Web** to monitor industrial machine health in real time. The project simulates industrial sensors using a Virtual Sensor Generator and predicts machine failures using a trained Random Forest model.

---

## 📌 Project Overview

Traditional maintenance is either:
- Reactive (repair after failure)
- Preventive (scheduled maintenance)

This project implements **Predictive Maintenance**, where Machine Learning predicts potential machine failures before they occur.

The system continuously generates sensor values, sends them to an AI model, and displays live machine health on a Flutter Web dashboard.

---

# 🚀 Features

- ✅ Virtual Industrial Sensor Simulator
- ✅ Machine Failure Prediction using AI
- ✅ Random Forest & XGBoost Model Comparison
- ✅ FastAPI REST API
- ✅ Flutter Web Dashboard
- ✅ Live Machine Health Monitoring
- ✅ Live Temperature & RPM Charts
- ✅ Dark Theme Industrial Dashboard
- ✅ Real-time Data Updates (Every Second)

---

# 🏗️ System Architecture

```
                AI4I 2020 Dataset
                       │
                       ▼
            Data Preprocessing & EDA
                       │
                       ▼
      Train Machine Learning Models
       ├── Random Forest
       └── XGBoost
                       │
                       ▼
      Best Model (Random Forest)
                       │
                       ▼
         Virtual Sensor Simulator
                       │
                       ▼
              FastAPI Backend
                       │
                       ▼
          Flutter Web Dashboard
                       │
                       ▼
      Live Machine Monitoring
```

---

# 🧠 Machine Learning Model

## Models Used

| Model | Purpose |
|--------|----------|
| Random Forest | Final Prediction Model |
| XGBoost | Performance Comparison |

### Selected Model

**Random Forest Classifier**

```python
RandomForestClassifier(
    class_weight='balanced',
    max_depth=10,
    random_state=42
)
```

---

# 📊 Input Features

The AI model predicts machine condition using the following features:

- Air Temperature
- Process Temperature
- RPM
- Torque
- Tool Wear
- Tool Wear Failure (TWF)
- Heat Dissipation Failure (HDF)
- Power Failure (PWF)
- Overstrain Failure (OSF)
- Random Failure (RNF)

Prediction Output:

- Healthy
- Failure

---

# 🛠️ Tech Stack

| Technology | Purpose |
|------------|----------|
| Python | Machine Learning |
| Scikit-Learn | Random Forest |
| XGBoost | Model Comparison |
| Pandas | Data Processing |
| NumPy | Numerical Operations |
| FastAPI | REST API |
| Flutter Web | Dashboard |
| Dart | Frontend |
| Google Colab | Model Training |

---

# 📂 Project Structure

```
AI-Powered-Predictive-Maintenance-System
│
├── backend/
│   ├── app.py
│   ├── virtual_sensor.py
│   ├── final_predictive_maintenance_model.pkl
│   └── requirements.txt
│
├── predictive_dashboard/
│   ├── lib/
│   ├── web/
│   ├── pubspec.yaml
│   └── ...
│
├── screenshots/
│   ├── dashboard.png
│   ├── feature_importance.png
│   ├── features.png
│   ├── model_comparison.png
│   └── simulator_output.png
│
├── Predictive_Maintenance_Model.ipynb
├── final_predictive_maintenance_model.pkl
└── README.md
```

---

# 📸 Project Screenshots

## Flutter Dashboard

![Dashboard](screenshots/dashboard.png)

---

## Model Comparison

![Model Comparison](screenshots/model_comparison.png)

---

## Feature Importance

![Feature Importance](screenshots/feature_importance.png)

---

## Model Features

![Features](screenshots/features.png)

---

## Virtual Sensor Simulator

![Simulator](screenshots/simulator_output.png)

---

# 🔄 Project Workflow

1. Load AI4I 2020 Predictive Maintenance Dataset
2. Perform Data Cleaning & EDA
3. Train Random Forest & XGBoost Models
4. Select the Best Model (Random Forest)
5. Save the Trained Model
6. Generate Real-Time Sensor Data using Virtual Sensor Simulator
7. Send Sensor Data to FastAPI Backend
8. Predict Machine Health
9. Return Prediction via REST API
10. Display Live Data on Flutter Dashboard

---

# ▶️ Installation

## Clone Repository

```bash
git clone https://github.com/naradx/AI-Powered-Predictive-Maintenance-System.git
```

---

## Backend Setup

```bash
cd backend

pip install -r requirements.txt

uvicorn app:app --reload
```

Open:

```
http://127.0.0.1:8000/docs
```

---

## Flutter Dashboard

```bash
cd predictive_dashboard

flutter pub get

flutter run -d chrome
```

---

# 📈 Future Improvements

- MQTT Integration
- Real IoT Sensors
- Cloud Deployment
- Predict Remaining Useful Life (RUL)
- Email/SMS Alerts
- Docker Deployment
- Database Integration
- Mobile Application

---

# 🎓 Academic Information

**Project Title**

AI-Powered Predictive Maintenance System for Physical AI

**Domain**

Artificial Intelligence | Machine Learning | IoT | Physical AI

---

# 👨‍💻 Author

**Sanju C**

B.Tech Computer Science & Engineering (IoT)

Amity University

GitHub: https://github.com/naradx

---

# ⭐ Support

If you found this project useful, consider giving it a ⭐ on GitHub!
