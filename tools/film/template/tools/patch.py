# Puts freshly rendered stills in place of scrambled frames, in one encode, and moves the film to standard video colour (bt709, tv range).
# usage: patch.py IN.mp4 STILLS_DIR OUT.mp4 FRAME [FRAME ..]
import subprocess, sys
src, d, out, fs = sys.argv[1], sys.argv[2], sys.argv[3], [int(x) for x in sys.argv[4:]]
c='out_color_matrix=bt709:out_range=tv,format=yuv420p'
g=[f'[0:v]scale=in_color_matrix=bt601:in_range=pc:{c}[m0]']
for i,f in enumerate(fs): g += [f'[{i+1}:v]scale={c}[p{i}]', f"[m{i}][p{i}]overlay=enable='eq(n,{f})':format=yuv420[m{i+1}]"]
g.append(f'[m{len(fs)}]setparams=range=tv:color_primaries=bt709:color_trc=bt709:colorspace=bt709[v]')
subprocess.run(['nice','ffmpeg','-v','error','-y','-i',src,*sum((['-i',f'{d}/{f}.png'] for f in fs),[]),'-filter_complex',';'.join(g),'-map','[v]','-map','0:a?','-c:v','libx264','-preset','medium','-crf','18','-pix_fmt','yuv420p','-color_range','tv','-colorspace','bt709','-color_primaries','bt709','-color_trc','bt709','-c:a','copy','-movflags','+faststart',out],check=True)
