# ComfyUI 0.42+ —— 支持 Krea2 / MOSS-Image
# EAS 官方镜像内 ComfyUI 0.16.3 不认识这两种架构，故自建。
# 基础镜像走 mirror.gcr.io（Docker Hub 官方缓存），海外构建机可达。
FROM mirror.gcr.io/pytorch/pytorch:2.7.1-cuda12.6-cudnn9-runtime

ENV DEBIAN_FRONTEND=noninteractive \
    PIP_NO_CACHE_DIR=1 \
    PYTHONUNBUFFERED=1

RUN apt-get update && apt-get install -y --no-install-recommends \
      git ca-certificates curl ffmpeg libgl1 libglib2.0-0 \
    && rm -rf /var/lib/apt/lists/*

RUN git clone --depth 1 https://github.com/comfyanonymous/ComfyUI.git /code/ComfyUI

WORKDIR /code/ComfyUI
RUN pip install --no-cache-dir -r requirements.txt

# 模型目录软链到 OSS 挂载点，启动命令就不用带任何 --data-dir / --base-directory
# 软链不校验目标存在，运行时 /mnt/data 挂载好即可生效
RUN rm -rf /code/ComfyUI/models && ln -s /mnt/data/models /code/ComfyUI/models

EXPOSE 8000
CMD ["python", "main.py", "--listen", "0.0.0.0", "--port", "8000"]
