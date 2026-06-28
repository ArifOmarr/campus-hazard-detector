from fastapi import FastAPI, UploadFile, File
from fastapi.middleware.cors import CORSMiddleware
from ultralytics import YOLO
from PIL import Image
import io

app = FastAPI()

# allow Flutter access
app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

# =========================
# LOAD MODELS
# =========================
model_arep = YOLO("weights/arep_best.pt")
model_ammar = YOLO("weights/ammar_best.pt")
model_naim = YOLO("weights/naim_best.pt")
model_zhafir = YOLO("weights/zhafir_best.pt")


@app.get("/")
def home():
    return {"message": "Backend is working"}


# =========================
# SEVERITY FUNCTION
# =========================
def get_severity(label):
    high_risk = [
        "pothole",
        "obstacle_on_walkway",
        "wet_slippery_walkway"
    ]

    medium_risk = [
        "fallen_branch",
        "abandoned_furniture",
        "improperly_parked_car"
    ]

    low_risk = [
        "dangling_wire",
        "improperly_parked_bicycle"
    ]

    if label in high_risk:
        return "HIGH"
    elif label in medium_risk:
        return "MEDIUM"
    else:
        return "LOW"


# =========================
# ACTION FUNCTION
# =========================
def get_action(severity):
    if severity == "HIGH":
        return "Avoid area immediately and report to maintenance"
    elif severity == "MEDIUM":
        return "Proceed carefully and notify campus security"
    else:
        return "Low risk, proceed normally"


# =========================
# PREDICT ENDPOINT
# =========================
@app.post("/predict")
async def predict(image: UploadFile = File(...)):

    # read image
    image_bytes = await image.read()
    img = Image.open(io.BytesIO(image_bytes)).convert("RGB")

    # run all models
    results = [
        ("arep", model_arep.predict(img, conf=0.25, verbose=False)[0]),
        ("ammar", model_ammar.predict(img, conf=0.25, verbose=False)[0]),
        ("naim", model_naim.predict(img, conf=0.25, verbose=False)[0]),
        ("zhafir", model_zhafir.predict(img, conf=0.25, verbose=False)[0]),
    ]

    detections = []
    labels = []
    confidences = []

    # extract predictions
    for name, result in results:
        if len(result.boxes) > 0:
            box = result.boxes[0]
            cls_id = int(box.cls[0])
            conf = float(box.conf[0])
            label = result.names[cls_id]

            detections.append({
                "model": name,
                "label": label,
                "confidence": round(conf, 4)
            })

            labels.append(label)
            confidences.append(conf)

    # no detection case
    if not detections:
        return {
            "status": "success",
            "final_label": "no hazard detected",
            "confidence": 0.0,
            "severity": "LOW",
            "action": "No action required",
            "models_used": 4,
            "detections": []
        }

    # =========================
    # META DECISION (simple voting)
    # =========================
    final_label = max(set(labels), key=labels.count)

    final_conf_list = [
        d["confidence"] for d in detections if d["label"] == final_label
    ]

    final_confidence = sum(final_conf_list) / len(final_conf_list)

    # =========================
    # SEVERITY + ACTION
    # =========================
    severity = get_severity(final_label)
    action = get_action(severity)

    # FINAL RESPONSE
    return {
        "status": "success",
        "final_label": final_label,
        "confidence": round(final_confidence, 4),
        "severity": severity,
        "action": action,
        "models_used": 4,
        "detections": detections
    }