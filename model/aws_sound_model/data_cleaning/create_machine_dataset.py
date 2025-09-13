import audo_file_processor as audio_processor


audio_files_path = '../dataset/'
backround_noise_files = '../dataset/backgrounds/'
output_path = '../machine_datasets/'


#generate_machine_dataset(audio_files_path, background_noise_files_path, spectrogram_type, output_path)
audio_processor.generate_machine_dataset(audio_files_path, backround_noise_files, 'melspectrogram', output_path)