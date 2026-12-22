"""Recria a locução sintética de rádio com Piper pt_BR-faber-medium e FFmpeg."""
from pathlib import Path
import subprocess
import sys
import wave
from piper_tts import PiperVoice

root = Path(__file__).resolve().parents[1]
voice = PiperVoice.load(sys.argv[1])
lines = [
    'Aqui é a central do cais. Bia deixou uma fita na torre. Encontre a gravação antes que percam o sinal.',
    'O primeiro paciente era o vigia do cais. Procure o prontuário quatorze na enfermaria. Ana assinou a ficha.',
    'A carga saiu de madrugada. Encontre o caminhão com o lacre do hospital. Cuidado com os saqueadores.',
    'A ponte fechou tarde demais. Proteja a posição enquanto copiamos a lista de evacuação.',
    'Último chamado. Ainda há um barco na marina. Leve o relatório da doutora Ana ao ponto de partida.',
    'A base ficou de pé. Hoje abrimos as portas para quem passou a noite do lado de fora.',
    'O barco acaba de partir. As fitas estão a bordo. Quem receber esta mensagem, avise as outras cidades.',
    'O protocolo da doutora Ana já está no ar. Todas as comunidades podem iniciar o tratamento.',
    'Esta é a última mensagem do cais. Estamos desligando a torre. Boa sorte a quem ficou.',
]
for index,line in enumerate(lines,1):
    path = root/'build'/'locucao.wav'
    with wave.open(str(path),'wb') as w:
        voice.synthesize_wav(line,w)
    subprocess.run(['ffmpeg','-loglevel','error','-y','-i',path,'-af',
        'highpass=f=260,lowpass=f=3550,acompressor=threshold=0.08:ratio=3,volume=1.7,alimiter=limit=0.9',
        '-ar','22050','-ac','1','-c:a','pcm_s16le',root/f'assets/radio/{index}.wav'],check=True)
