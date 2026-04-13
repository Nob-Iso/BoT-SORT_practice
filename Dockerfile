# ベースイメージ(CUDA)の指定
FROM nvidia/cuda:11.3.1-cudnn8-devel-ubuntu20.04

# タイムゾーン設定(apt-get install時の対話プロンプト回避)
ENV DEBIAN_FRONTEND=noninteractive
ENV TZ=Asia/Tokyo

# 必要なパッケージをインストール + Python 3.8
RUN apt-get update && apt-get install -y \
    python3.8 python3.8-venv python3.8-dev \
    python3-pip git vim \
    libgl1 libglib2.0-0 \
    zip htop screen wget curl

# 作業ディレクトリを設定
WORKDIR /app

# Python 3.8 仮想環境の作成
RUN python3.8 -m venv /app/.venv

# 仮想環境をアクティベートするコマンドを.bashrcに追加
RUN echo "source /app/.venv/bin/activate" >> /root/.bashrc

# pip のアップグレード
RUN /app/.venv/bin/pip install --upgrade pip

# PyTorchのインストール (BoT-SORT推奨: torch 1.11.0 + CUDA 11.3)
RUN /app/.venv/bin/pip install torch==1.11.0+cu113 torchvision==0.12.0+cu113 torchaudio==0.11.0 --extra-index-url https://download.pytorch.org/whl/cu113

# YOLOv7のセットアップ
RUN git clone https://github.com/WongKinYiu/yolov7.git /app/yolov7
RUN /app/.venv/bin/pip install -r /app/yolov7/requirements.txt

# BoT-SORTのセットアップ
RUN git clone https://github.com/NirAharon/BoT-SORT.git /app/BoT-SORT && \
    /app/.venv/bin/pip install -r /app/BoT-SORT/requirements.txt && \
    cd /app/BoT-SORT && /app/.venv/bin/python3 setup.py develop

# BoT-SORT追加依存パッケージのインストール
RUN /app/.venv/bin/pip install cython && \
    /app/.venv/bin/pip install 'git+https://github.com/cocodataset/cocoapi.git#subdirectory=PythonAPI' && \
    /app/.venv/bin/pip install cython_bbox faiss-gpu

# imgcatのインストール
RUN curl -Lo /usr/local/bin/imgcat https://iterm2.com/utilities/imgcat && \
    chmod +x /usr/local/bin/imgcat

# コンテナの起動時にbashを実行
CMD ["/bin/bash"]
