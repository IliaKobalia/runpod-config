FROM runpod/worker-comfyui:5.10.0-base

ENV DEBIAN_FRONTEND=noninteractive \
    PIP_NO_CACHE_DIR=1

RUN apt-get update && apt-get install -y --no-install-recommends \
    git \
    wget \
    && rm -rf /var/lib/apt/lists/*

RUN git clone --depth=1 https://github.com/welltop-cn/ComfyUI-TeaCache.git /comfyui/custom_nodes/ComfyUI-TeaCache && \
    if [ -f /comfyui/custom_nodes/ComfyUI-TeaCache/requirements.txt ]; then \
        pip install -r /comfyui/custom_nodes/ComfyUI-TeaCache/requirements.txt; \
    fi

RUN python3 -c "import torch; print('torch:', torch.__version__, 'cuda:', torch.version.cuda)" && \
    pip install --no-build-isolation sageattention || echo "WARN: sageattention wheel skipped, fallback to default attention"

RUN mkdir -p /comfyui/models/unet \
             /comfyui/models/vae \
             /comfyui/models/clip

RUN wget -q --show-progress -O /comfyui/models/unet/wan2.1_t2v_14B_fp8_e4m3fn.safetensors \
    "https://huggingface.co/Comfy-Org/Wan_2.1_ComfyUI_repackaged/resolve/main/split_files/diffusion_models/wan2.1_t2v_14B_fp8_e4m3fn.safetensors" && \
    wget -q --show-progress -O /comfyui/models/vae/wan_2.1_vae.safetensors \
    "https://huggingface.co/Comfy-Org/Wan_2.1_ComfyUI_repackaged/resolve/main/split_files/vae/wan_2.1_vae.safetensors" && \
    wget -q --show-progress -O /comfyui/models/clip/umt5_xxl_fp8_e4m3fn_scaled.safetensors \
    "https://huggingface.co/Comfy-Org/Wan_2.1_ComfyUI_repackaged/resolve/main/split_files/text_encoders/umt5_xxl_fp8_e4m3fn_scaled.safetensors"
