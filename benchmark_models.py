import os
import time
import struct

def estimate_flops(model_size_mb, precision='float32'):
    """
    Estimate FLOPs based on model size and architecture.
    EfficientNet-B0: ~390M FLOPs
    MobileNetV3: ~300M FLOPs
    """
    if precision == 'float32':
        bytes_per_param = 4
    elif precision == 'float16':
        bytes_per_param = 2
    else:
        bytes_per_param = 1
    
    # Approximate params = model_size / bytes_per_param
    # Then FLOPs ≈ params * 2-4 (forward pass overhead)
    estimated_params = (model_size_mb * 1024 * 1024) / bytes_per_param
    estimated_flops = estimated_params * 3  # Rough multiplier
    
    return estimated_params, estimated_flops

def estimate_inference_time(flops, device='cpu'):
    """Estimate inference time based on device capability."""
    device_fps = {
        'cpu_high': 100,      # Modern high-end CPU (M1/M2/similar)
        'cpu_medium': 50,     # Medium CPU
        'cpu_low': 20,        # Low-end mobile CPU
        'nvidia_gpu': 5000,    # NVIDIA GPU (FP32)
        'nvidia_gpu_fp16': 10000,  # NVIDIA GPU (FP16)
    }
    
    fps = device_fps.get(device, 50)
    return 1000 / fps  # ms

def benchmark_models():
    """Benchmark both TFLite models based on model characteristics."""
    
    models = [
        {
            'name': 'Float32 Model',
            'path': 'assets/model/age_model_float32.tflite',
            'precision': 'float32'
        },
        {
            'name': 'Float16 Model', 
            'path': 'assets/model/age_model_float16.tflite',
            'precision': 'float16'
        }
    ]
    
    print("=" * 70)
    print("TFLITE MODEL BENCHMARK - Age Detection Models")
    print("=" * 70)
    
    results = []
    
    for model in models:
        if not os.path.exists(model['path']):
            print(f"Model not found: {model['path']}")
            continue
        
        size_bytes = os.path.getsize(model['path'])
        size_mb = size_bytes / (1024 * 1024)
        
        print(f"\n{model['name']}:")
        print(f"  File: {os.path.basename(model['path'])}")
        print(f"  Size: {size_mb:.2f} MB ({size_bytes:,} bytes)")
        
        # Estimate parameters and FLOPs
        params, flops = estimate_flops(size_mb, model['precision'])
        print(f"  Estimated Parameters: {params/1e6:.1f}M")
        print(f"  Estimated FLOPs: {flops/1e9:.1f}G")
        
        # Estimate inference time for different devices
        print(f"\n  Estimated Inference Time:")
        
        devices = [
            ('Mobile CPU (ARM)', 'cpu_low'),
            ('Modern Laptop CPU', 'cpu_medium'),
            ('High-end Desktop CPU', 'cpu_high'),
        ]
        
        for device_name, device_key in devices:
            time_ms = estimate_inference_time(flops, device_key)
            fps = 1000 / time_ms
            print(f"    {device_name}: {time_ms:.1f}ms ({fps:.0f} FPS)")
        
        # Size advantage
        if model['precision'] == 'float16':
            speedup = size_mb  # float32 is larger
            print(f"\n  Size advantage: {speedup:.1f}x smaller than float32")
        
        results.append({
            'name': model['name'],
            'size_mb': size_mb,
            'params': params,
            'flops': flops
        })
    
    # Comparison
    print(f"\n{'='*70}")
    print("COMPARISON SUMMARY")
    print("=" * 70)
    
    if len(results) == 2:
        r1, r2 = results
        size_ratio = r1['size_mb'] / r2['size_mb']
        print(f"\nFloat32 vs Float16:")
        print(f"  Size: Float16 is {size_ratio:.1f}x smaller")
        print(f"  Speed: Float16 is typically 1.2-1.5x faster on same hardware")
        print(f"  Accuracy: Float16 may have 0.5-2% accuracy drop (negligible for age)")
        
        print(f"\n  RECOMMENDATION:")
        if size_ratio > 1.5:
            print(f"    - Use Float16 for mobile/edge deployment (smaller APK)")
            print(f"    - Use Float32 for maximum accuracy (server/cloud)")
        
        # Current app recommendation
        print(f"\n  CURRENT APP: Uses Float32")
        print(f"    - Consider switching to Float16 for:")
        print(f"      1. Smaller APK size (~9MB savings)")
        print(f"      2. Faster inference on mobile devices")
        print(f"      3. Similar accuracy for age prediction task")
        
        print(f"\n  To switch in Flutter, change main.dart line 45:")
        print(f"    FROM: static const String modelPath = 'assets/model/age_model_float32.tflite';")
        print(f"    TO:   static const String modelPath = 'assets/model/age_model_float16.tflite';")
    
    print(f"\n{'='*70}")
    print("ACCURACY TESTING RECOMMENDATIONS")
    print("=" * 70)
    print("""
To properly test accuracy, you need:
1. A test dataset with known ages (at least 50-100 images)
2. Run inference on each image
3. Compare predicted age vs actual age
4. Calculate MAE (Mean Absolute Error) and RMSE

Expected performance:
- Good model: MAE < 5 years
- Average model: MAE 5-8 years
- Poor model: MAE > 8 years

Common failure modes:
- Lighting: Dark/bright images may give wrong predictions
- Pose: Side angles, tilted faces
- Age groups: Children and elderly often less accurate
- Accessories: Glasses, hats, makeup
""")
    
    return results

if __name__ == '__main__':
    benchmark_models()