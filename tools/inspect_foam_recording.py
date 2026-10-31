from pathlib import Path
import cv2

source = r"C:\Users\crist\AppData\Local\Packages\Microsoft.ScreenSketch_8wekyb3d8bbwe\TempState\Recordings\20261030-1509-04.1458157.mp4"
out = Path(__file__).resolve().parents[1] / ".validation/foam_recording"
out.mkdir(exist_ok=True)
cap = cv2.VideoCapture(source)
count = int(cap.get(cv2.CAP_PROP_FRAME_COUNT))
for i, fraction in enumerate([0.0,0.25,0.5,0.75,0.95]):
    cap.set(cv2.CAP_PROP_POS_FRAMES, int((count-1)*fraction))
    ok, frame = cap.read()
    if ok:
        cv2.imwrite(str(out / f"sample_{i}.png"), frame)
cap.release()
