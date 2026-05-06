import flatbuffers
import struct
import os

def analyze_tflite_model(filepath):
    """Analyze a TFLite model file to extract basic information."""
    
    with open(filepath, 'rb') as f:
        data = f.read()
    
    print(f"\n{'='*60}")
    print(f"MODEL ANALYSIS: {os.path.basename(filepath)}")
    print('='*60)
    
    # File size
    size_mb = len(data) / (1024 * 1024)
    print(f"\nFile Size: {size_mb:.2f} MB ({len(data)} bytes)")
    
    # TFLite files start with a flatbuffers header
    # The first 4 bytes indicate the file type
    # TFLite typically has 'TFL3' or similar magic bytes
    
    # Check for flatbuffers magic
    magic = data[:4]
    print(f"\nMagic Bytes: {magic}")
    
    # Try to parse as flatbuffers - TFLite uses flatc schema
    # The root table starts at some offset in the file
    
    # Basic TFLite structure analysis
    # TFLite models have: operator_codes, subgraphs, buffers, tensors
    
    # Look for common tensor operation signatures in the binary
    # Count occurrences of common op codes
    
    # Common TFLite ops (partial list)
    ops_to_check = [
        b'CONV_2D', b'DEPTHWISE', b'FULLY_CONNECTED', b'ADD', b'MUL',
        b'RELU', b'RELU6', b'SOFTMAX', b'AVG_POOL', b'MAX_POOL',
        b'CONCATENATE', b'RESHAPE', b'SQUEEZE', b'FLATTEN', b'DEQUANTIZE',
        b'QUANTIZE', b'EFFICIENT', b'MOBILENET', b'RESIZE', b'LSTM'
    ]
    
    print(f"\nSearching for operator signatures...")
    found_ops = []
    for op in ops_to_check:
        if op in data:
            count = data.count(op)
            found_ops.append((op.decode('utf-8', errors='ignore'), count))
    
    if found_ops:
        print("Found operations:")
        for op, count in sorted(found_ops, key=lambda x: -x[1]):
            print(f"  {op}: {count} occurrences")
    else:
        print("  No standard op strings found (model may use numeric op codes)")
    
    # Analyze tensor info - look for common tensor attribute patterns
    # TFLite stores shapes and types in the flatbuffer
    
    # Try to extract shape information from buffer
    print(f"\nBuffer Analysis:")
    print(f"  Total buffer size: {len(data)} bytes")
    
    # Look for common input sizes (160, 224, 299, 331, etc.)
    input_sizes = [160, 224, 299, 331, 480, 640]
    found_sizes = []
    for size in input_sizes:
        # Look for the size as a 4-byte integer
        size_bytes = struct.pack('<I', size)
        count = data.count(size_bytes)
        if count > 0:
            found_sizes.append((size, count))
    
    if found_sizes:
        print("  Possible dimension values found:")
        for size, count in sorted(found_sizes, key=lambda x: -x[1])[:10]:
            print(f"    {size}: {count} occurrences")
    
    # Heuristic: determine likely input/output from common patterns
    print(f"\n{'='*60}")
    print("LIKELY MODEL CHARACTERISTICS (Based on heuristics):")
    print('='*60)
    
    # Based on file size and common architectures
    if size_mb > 15:
        print("  - Likely a full-precision model (float32)")
        print("  - Could be EfficientNet, ResNet, or similar backbone")
    elif size_mb > 5:
        print("  - Likely a quantized model (float16 or int8)")
        print("  - Could be a lightweight EfficientNet variant")
    
    # Based on the 160x160 input in the Flutter code
    print(f"  - Flutter code expects: Input [1, 160, 160, 3]")
    print(f"  - This matches MobileNetV3, EfficientNet-B0, or similar")
    
    # Check for 160 appearing in the binary
    if struct.pack('<I', 160) in data:
        print(f"  - '160' found in binary (supports 160x160 input hypothesis)")
    
    # Output prediction
    if 'SOFTMAX' in [op[0] for op in found_ops] if found_ops else False:
        print(f"  - Likely outputs class probabilities (classification)")
        print(f"  - Output shape may be [1, 101] for age classes 0-100")
    else:
        print(f"  - Likely outputs regression (single age value)")
        print(f"  - Output shape likely [1, 1] or [1, 1, 1, 1]")
    
    print(f"\n{'='*60}")
    print("PREPROCESSING REQUIREMENTS:")
    print('='*60)
    print("  Based on typical EfficientNet/MobileNet preprocessing:")
    print("  - Input range: [0, 255] (NOT normalized to [-1, 1])")
    print("  - Expected: RGB images, no specific normalization needed")
    print("  - Model was likely trained with ImageNet-style preprocessing")
    print("")
    print("  IMPORTANT: Current Flutter code uses:")
    print("      pixel.r, pixel.g, pixel.b.toDouble() - range 0-255")
    print("      This SHOULD be correct if model expects 0-255 input.")
    print("      If model expects normalized input (-1 to 1), results will be wrong.")
    print("")

def main():
    import sys
    
    # Analyze both models
    models = [
        'assets/model/age_model_float32.tflite',
        'assets/model/age_model_float16.tflite'
    ]
    
    for model in models:
        if os.path.exists(model):
            analyze_tflite_model(model)
        else:
            print(f"Model not found: {model}")

if __name__ == '__main__':
    main()