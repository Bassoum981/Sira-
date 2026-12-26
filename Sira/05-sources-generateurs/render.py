import sys, os, importlib, glob
import cairosvg
from PIL import Image
sys.path.insert(0,'.')
def svgdoc(inner,label=''):
    return f'<svg xmlns="http://www.w3.org/2000/svg" width="320" height="240" viewBox="0 0 320 240" role="img" aria-label="{label}">{inner}</svg>'
def sheet(items,out,cols=4,W=480,H=360):
    rows=(len(items)+cols-1)//cols
    sh=Image.new('RGB',(cols*W,rows*H),'white')
    import io
    for i,(name,svg) in enumerate(items):
        png=cairosvg.svg2png(bytestring=svg.encode(),output_width=W-12)
        im=Image.open(io.BytesIO(png)).convert('RGBA')
        sh.paste(im,((i%cols)*W+6,(i//cols)*H+6),im)
    sh.save(out)
