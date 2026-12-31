FROM runpod/worker-comfyui:5.10.0-base

ENV DEBIAN_FRONTEND=noninteractive \
    PIP_NO_CACHE_DIR=1

RUN apt-get update && apt-get install -y --no-install-recommends \
    wget \
    ca-certificates \
    && rm -rf /var/lib/apt/lists/*

RUN mkdir -p /comfyui/models/unet \
             /comfyui/models/vae \
             /comfyui/models/clip \
             /comfyui/models/upscale_models

RUN wget --tries=10 --retry-connrefused --waitretry=5 --timeout=30 -q --show-progress \
    -O /comfyui/models/unet/wan2.1_t2v_14B_fp8_e4m3fn.safetensors \
    "https://huggingface.co/Comfy-Org/Wan_2.1_ComfyUI_repackaged/resolve/main/split_files/diffusion_models/wan2.1_t2v_14B_fp8_e4m3fn.safetensors" && \
    wget --tries=10 --retry-connrefused --waitretry=5 --timeout=30 -q --show-progress \
    -O /comfyui/models/vae/wan_2.1_vae.safetensors \
    "https://huggingface.co/Comfy-Org/Wan_2.1_ComfyUI_repackaged/resolve/main/split_files/vae/wan_2.1_vae.safetensors" && \
    wget --tries=10 --retry-connrefused --waitretry=5 --timeout=30 -q --show-progress \
    -O /comfyui/models/clip/umt5_xxl_fp8_e4m3fn_scaled.safetensors \
    "https://huggingface.co/Comfy-Org/Wan_2.1_ComfyUI_repackaged/resolve/main/split_files/text_encoders/umt5_xxl_fp8_e4m3fn_scaled.safetensors" && \
    wget --tries=10 --retry-connrefused --waitretry=5 --timeout=30 -q --show-progress \
    -O /comfyui/models/upscale_models/4x-UltraSharp.pth \
    "https://huggingface.co/Kim2091/UltraSharp/resolve/main/4x-UltraSharp.pth"
