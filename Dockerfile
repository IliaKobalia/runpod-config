FROM runpod/worker-comfyui:5.10.0-base

ENV DEBIAN_FRONTEND=noninteractive \
    PIP_NO_CACHE_DIR=1

# Системные утилиты для скачивания и работы с репозиториями
RUN apt-get update && apt-get install -y --no-install-recommends \
    git \
    wget \
    && rm -rf /var/lib/apt/lists/*

# Ускорение кэширования шагов для нативных нод Wan 2.1 в ComfyUI
RUN git clone --depth=1 https://github.com/welltop-cn/ComfyUI-TeaCache.git /comfyui/custom_nodes/ComfyUI-TeaCache && \
    if [ -f /comfyui/custom_nodes/ComfyUI-TeaCache/requirements.txt ]; then \
        pip install -r /comfyui/custom_nodes/ComfyUI-TeaCache/requirements.txt; \
    fi

# Попытка поставить SageAttention (без падения билда, если колесо не совпало с CUDA/PyTorch образа)
RUN python3 -c "import torch; print('torch:', torch.__version__, 'cuda:', torch.version.cuda)" && \
    pip install --no-build-isolation sageattention || echo "WARN: sageattention wheel skipped, fallback to default attention"

# Фиксируем совместимый huggingface-hub под установленный transformers (устраняет конфликт при старте)
RUN pip install --force-reinstall --no-deps "huggingface-hub>=0.34.0,<1.0"

# Папки под модели Wan 2.1
RUN mkdir -p /comfyui/models/unet \
             /comfyui/models/vae \
             /comfyui/models/clip

# Веса Wan 2.1 T2V 14B FP8 + VAE + text encoder
RUN wget -q --show-progress -O /comfyui/models/unet/wan2.1_t2v_14B_fp8_e4m3fn.safetensors \
    "https://huggingface.co/Comfy-Org/Wan_2.1_ComfyUI_repackaged/resolve/main/split_files/diffusion_models/wan2.1_t2v_14B_fp8_e4m3fn.safetensors" && \
    wget -q --show-progress -O /comfyui/models/vae/wan_2.1_vae.safetensors \
    "https://huggingface.co/Comfy-Org/Wan_2.1_ComfyUI_repackaged/resolve/main/split_files/vae/wan_2.1_vae.safetensors" && \
    wget -q --show-progress -O /comfyui/models/clip/umt5_xxl_fp8_e4m3fn_scaled.safetensors \
    "https://huggingface.co/Comfy-Org/Wan_2.1_ComfyUI_repackaged/resolve/main/split_files/text_encoders/umt5_xxl_fp8_e4m3fn_scaled.safetensors"
