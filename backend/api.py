from fastapi import FastAPI
from datetime import datetime
from fastapi.middleware.cors import CORSMiddleware
import pandas as pd
import joblib


from simulator import VirtualSensor

app = FastAPI(title="Predictive Maintenance API")

app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

# Load ML model
model = joblib.load("final_predictive_maintenance_model.pkl")

# Create ONE virtual machine
machine = VirtualSensor()

@app.get("/")
def home():
    return {"message": "Predictive Maintenance API Running"}

@app.get("/predict")
def predict():

    sensor_df, health, machine_state = machine.update()

    prediction = int(model.predict(sensor_df)[0])

    status = "Healthy"

    if prediction == 1:
        status = "Failure Predicted"

    response = sensor_df.iloc[0].to_dict()

    response["Prediction"] = prediction
    response["Health"] = health
    response["Machine_State"] = machine_state
    response["Timestamp"] = datetime.now().strftime("%H:%M:%S")
    response["Status"] = status

    return response