import os
import numpy as np
import librosa
import matplotlib.pyplot as plt
from pydub import AudioSegment
import librosa.display
import random

# 3 seconds @ 48000 Hz
SAMPLE_DURATION = 3
SAMPLE_RATE = 48000
SAMPLE_LEN = SAMPLE_RATE * SAMPLE_DURATION
HOP_SIZE = SAMPLE_LEN // 2  # 50% overlap

# Supported audio formats
audio_extensions = [
    '.aac', '.aiff', '.alac', '.ape', '.flac', '.m4a', '.mp3', '.ogg', '.opus', 
    '.wav', '.wma', '.au', '.pcm', '.raw', '.smp', '.spx', '.mka', '.wv', 
    '.tta', '.dsf', '.dff', '.aob', '.caf', '.xm', '.mod'
]

# File handling helpers
def get_file_info(file):
    name, extension = os.path.splitext(file)
    return name, extension

def get_file_name(file):
    return get_file_info(file)[0]

def get_file_extension(file):
    return get_file_info(file)[1].lower()

def is_audio_file(file):
    return get_file_extension(file) in audio_extensions

def is_wav(file):
    return get_file_extension(file) == '.wav'

def convert_to_wav(file):
    if is_wav(file):
        return file

    wav_file = get_file_name(file) + '.wav'
    if os.path.exists(wav_file):  # Avoid redundant conversions
        return wav_file

    audio = AudioSegment.from_file(file)
    audio.export(wav_file, format='wav')
    return wav_file

# Layer multiple background noises over an audio file
def layer_audio(audio, noise_files):
    composite_noise = AudioSegment.silent(duration=len(audio))

    for noise_file in noise_files:
        noise = AudioSegment.from_file(noise_file)[:len(audio)]  # Trim noise to match audio length
        composite_noise = composite_noise.overlay(noise)

    return audio.overlay(composite_noise)

# Normalize the audio to match sample rate
def normalize_audio(audio_file):
    if not is_wav(audio_file):
        audio_file = convert_to_wav(audio_file)

    # Load the audio file
    audio, _ = librosa.load(audio_file, sr=SAMPLE_RATE, mono=True)
    return audio  # Keep full-length audio without padding

# Extract overlapping windows from the audio
def extract_audio_windows(audio, window_size=SAMPLE_LEN, hop_size=HOP_SIZE):
    windows = []
    for start in range(0, len(audio) - window_size + 1, hop_size):
        windows.append(audio[start:start + window_size])
    return windows

# Convert audio to spectrogram
def generate_spectrogram(audio, spectrogram_type='melspectrogram'):
    if spectrogram_type == 'melspectrogram':
        spectrogram = librosa.feature.melspectrogram(y=audio, sr=SAMPLE_RATE)
    elif spectrogram_type == 'chroma_stft':
        spectrogram = librosa.feature.chroma_stft(y=audio, sr=SAMPLE_RATE)
    elif spectrogram_type == 'chroma_cqt':
        spectrogram = librosa.feature.chroma_cqt(y=audio, sr=SAMPLE_RATE)
    elif spectrogram_type == 'chroma_cens':
        spectrogram = librosa.feature.chroma_cens(y=audio, sr=SAMPLE_RATE)
    elif spectrogram_type == 'spectral_centroid':
        spectrogram = librosa.feature.spectral_centroid(y=audio, sr=SAMPLE_RATE)
    elif spectrogram_type == 'spectral_bandwidth':
        spectrogram = librosa.feature.spectral_bandwidth(y=audio, sr=SAMPLE_RATE)
    elif spectrogram_type == 'spectral_contrast':
        spectrogram = librosa.feature.spectral_contrast(y=audio, sr=SAMPLE_RATE)
    elif spectrogram_type == 'spectral_flatness':
        spectrogram = librosa.feature.spectral_flatness(y=audio)
    elif spectrogram_type == 'spectral_rolloff':
        spectrogram = librosa.feature.spectral_rolloff(y=audio, sr=SAMPLE_RATE)
    elif spectrogram_type == 'poly_features':
        spectrogram = librosa.feature.poly_features(y=audio, sr=SAMPLE_RATE)
    elif spectrogram_type == 'tonnetz':
        spectrogram = librosa.feature.tonnetz(y=audio, sr=SAMPLE_RATE)
    elif spectrogram_type == 'rmse':
        spectrogram = librosa.feature.rms(y=audio)
    elif spectrogram_type == 'zero_crossing_rate':
        spectrogram = librosa.feature.zero_crossing_rate(y=audio)
    else:
        raise ValueError('Invalid spectrogram type')

    return spectrogram

# Save spectrogram as an image
def save_spectrogram(spectrogram, file):
    plt.figure(figsize=(10, 4))
    librosa.display.specshow(librosa.power_to_db(spectrogram, ref=np.max), sr=SAMPLE_RATE, cmap='viridis')
    plt.axis('off')  # Remove axes for cleaner images
    plt.savefig(file, bbox_inches='tight', pad_inches=0)
    plt.close()

# Get list of audio files
def get_audio_files(path, exclude='backgrounds'):
    audio_files = []
    for root, _, files in os.walk(path):
        if exclude in root:
            continue
        for file in files:
            if is_audio_file(file):
                audio_files.append(os.path.relpath(os.path.join(root, file), path))
    return audio_files

# Generate dataset with background noise augmentation
def generate_machine_dataset(audio_files_path, background_noise_files_path, spectrogram_type, output_path):
    os.makedirs(output_path, exist_ok=True)
    dataset_splits = ['train', 'test', 'validate']
    for folder in dataset_splits:
        os.makedirs(os.path.join(output_path, folder), exist_ok=True)

    audio_files = get_audio_files(audio_files_path)
    background_noises = get_audio_files(background_noise_files_path, 'nothing')
    background_noises = [os.path.join(background_noise_files_path, noise) for noise in background_noises]

    for audio_file in audio_files:
        audio_file_path = os.path.join(audio_files_path, audio_file)

        file_info = get_file_name(audio_file).split('\\')
        
        # Normalize and extract overlapping windows
        full_audio = normalize_audio(audio_file_path)
        windows = extract_audio_windows(full_audio)

        for w_idx, window in enumerate(windows):
            # Randomly assign this window to train, test, or validate
            split_folder = random.choices(['train', 'test', 'validate'], weights=[0.8, 0.1, 0.1])[0]
            class_folder = os.path.join(output_path, split_folder, file_info[0])
            os.makedirs(class_folder, exist_ok=True)

            # Convert window to AudioSegment
            audio_segment = AudioSegment(
                (window * 32767).astype(np.int16).tobytes(),
                frame_rate=SAMPLE_RATE,
                sample_width=2,
                channels=1
            )

            # Apply composite background noise
            if background_noises:
                for j in range(3):  # Generate multiple augmented versions
                    selected_noises = list(np.random.choice(background_noises, size=min(3, len(background_noises)), replace=False))
                    augmented_audio = layer_audio(audio_segment, selected_noises)
                    augmented_audio = np.array(augmented_audio.get_array_of_samples()).astype(np.float32) / 32767.0

                    # Generate and save spectrogram
                    spectrogram_path = os.path.join(class_folder, f"{file_info[1]}_win{w_idx}_aug{j}.png")
                    augmented_spectrogram = generate_spectrogram(augmented_audio, spectrogram_type)
                    save_spectrogram(augmented_spectrogram, spectrogram_path)


