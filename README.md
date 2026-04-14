# pytorch-env

## PyTorch GPU認識テスト

Dockerコンテナ内のPyTorchから、ホストマシンのGPUが正しく認識されているかを確認するための環境です。

## 実行手順

リポジトリのクローンからディレクトリ移動
```bash
git clone <URL>
cd pytorch-env
```

イメージのビルドからコンテナ起動まで
```bash
docker compose run pytorch_container
```

pythonの対話モード
```bash
python
```

torchをインポート
```python
import torch
```

gpuを認識しているか確認(trueが返ってくればok)
```python
torch.cuda.is_available()
```

---

## COCO128を使ったYOLOv7テスト

### 1. コンテナをビルド

```bash
docker compose build
```

### 2. コンテナに入ってCOCO128をダウンロード

```bash
docker compose run pytorch_container
```

コンテナ内で以下を実行します。

ディレクトリ移動：
```bash
cd /app/yolov7
```

COCO128をダウンロード（約6MB）：
```bash
wget https://ultralytics.com/assets/coco128.zip -O /tmp/coco128.zip
```

`/app/yolov7/coco128/` に展開：
```bash
unzip /tmp/coco128.zip -d /app/yolov7/
```

yamlファイルを作成：
```bash
cat > /app/yolov7/data/coco128.yaml << 'EOF'
path: /app/yolov7/coco128
train: /app/yolov7/coco128/images/train2017
val: /app/yolov7/coco128/images/train2017

nc: 80
names: ['person', 'bicycle', 'car', 'motorcycle', 'airplane', 'bus', 'train', 'truck', 'boat', 'traffic light',
        'fire hydrant', 'stop sign', 'parking meter', 'bench', 'bird', 'cat', 'dog', 'horse', 'sheep', 'cow',
        'elephant', 'bear', 'zebra', 'giraffe', 'backpack', 'umbrella', 'handbag', 'tie', 'suitcase', 'frisbee',
        'skis', 'snowboard', 'sports ball', 'kite', 'baseball bat', 'baseball glove', 'skateboard', 'surfboard',
        'tennis racket', 'bottle', 'wine glass', 'cup', 'fork', 'knife', 'spoon', 'bowl', 'banana', 'apple',
        'sandwich', 'orange', 'broccoli', 'carrot', 'hot dog', 'pizza', 'donut', 'cake', 'chair', 'couch',
        'potted plant', 'bed', 'dining table', 'toilet', 'tv', 'laptop', 'mouse', 'remote', 'keyboard',
        'cell phone', 'microwave', 'oven', 'toaster', 'sink', 'refrigerator', 'book', 'clock', 'vase',
        'scissors', 'teddy bear', 'hair drier', 'toothbrush']
EOF
```

### 3. COCO128でテスト実行

```bash
python test.py --data data/coco128.yaml --img 640 --batch 32 --conf 0.001 --iou 0.65 --device 0 --weights yolov7.pt --name yolov7_640_val
```

---

## BoT-SORTのデモ実行

### 1. 事前学習済みモデルのダウンロード

コンテナ内で以下を実行します。

ディレクトリを作成：
```bash
mkdir -p /app/BoT-SORT/pretrained
```

モデルをダウンロード：
```bash
wget -O /app/BoT-SORT/pretrained/yolov7-d6.pt https://github.com/WongKinYiu/yolov7/releases/download/v0.1/yolov7-d6.pt
```

### 2. デモを実行

ディレクトリ移動：
```bash
cd /app/BoT-SORT
```

デモを実行：
```bash
python3 tools/mc_demo_yolov7.py --weights pretrained/yolov7-d6.pt --source /app/BoT-SORT/yolov7/inference/images/ --fuse-score --agnostic-nms
```

### 3. 動画ファイルで実行

テスト用の動画をダウンロード：
```bash
curl -L https://github.com/intel-iot-devkit/sample-videos/raw/master/face-demographics-walking.mp4 -o test.mp4
```

動画に対してデモを実行：
```bash
python3 tools/mc_demo_yolov7.py --weights pretrained/yolov7-d6.pt --source /app/BoT-SORT/test.mp4 --fuse-score --agnostic-nms
```

ffmpegをインストール：
```bash
apt-get update && apt-get install -y ffmpeg
```

fps=1で画像に切り出し：
```bash
ffmpeg -i runs/detect/exp/test.mp4 -vf fps=1 /tmp/frame_%03d.jpg
```

imgcatで1フレームごとに視聴：
```bash
imgcat /tmp/frame_*.jpg
```

フレーム画像を削除する際のコマンドメモ：
```bash
rm /tmp/frame_*.jpg
```

---

## Inferenceの実行

### 1. detect.py を実行

コンテナ内で以下を実行します。

```bash
python detect.py --weights yolov7.pt --conf 0.25 --img-size 640 --source inference/images/
```

結果は `runs/detect/exp/` 以下に保存されます。

### 2. 出力画像の確認

`imgcat` を使ってターミナル上で画像を確認できます。

```bash
imgcat /app/yolov7/runs/detect/exp/horses.jpg
```
