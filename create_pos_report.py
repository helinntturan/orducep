import subprocess, sys

# python-docx kütüphanesini kur
subprocess.check_call([sys.executable, "-m", "pip", "install", "python-docx", "-q"])

from docx import Document
from docx.shared import Pt, Cm, RGBColor, Inches
from docx.enum.text import WD_ALIGN_PARAGRAPH
from docx.enum.table import WD_ALIGN_VERTICAL
from docx.oxml.ns import qn
from docx.oxml import OxmlElement
import datetime

doc = Document()

# ---- Sayfa yapısı ----
section = doc.sections[0]
section.page_width  = Cm(21)
section.page_height = Cm(29.7)
section.top_margin    = Cm(2.5)
section.bottom_margin = Cm(2.5)
section.left_margin   = Cm(2.5)
section.right_margin  = Cm(2.5)

# ---- Stiller ----
styles = doc.styles
normal = styles['Normal']
normal.font.name = 'Calibri'
normal.font.size = Pt(10)

def set_cell_border(cell, top=None, bottom=None, left=None, right=None):
    tc = cell._tc
    tcPr = tc.get_or_add_tcPr()
    tcBorders = OxmlElement('w:tcBorders')
    for side, val in [('top',top),('bottom',bottom),('left',left),('right',right)]:
        if val:
            el = OxmlElement(f'w:{side}')
            el.set(qn('w:val'), val.get('val','single'))
            el.set(qn('w:sz'), str(val.get('sz', 4)))
            el.set(qn('w:space'), '0')
            el.set(qn('w:color'), val.get('color','000000'))
            tcBorders.append(el)
    tcPr.append(tcBorders)

def set_cell_bg(cell, color_hex):
    tc = cell._tc
    tcPr = tc.get_or_add_tcPr()
    shd = OxmlElement('w:shd')
    shd.set(qn('w:val'), 'clear')
    shd.set(qn('w:color'), 'auto')
    shd.set(qn('w:fill'), color_hex)
    tcPr.append(shd)

# ============================
# BAŞLIK BLOĞU
# ============================
# Şirket adı
h = doc.add_heading('POSLU TAKSİ', level=1)
h.alignment = WD_ALIGN_PARAGRAPH.CENTER
h.runs[0].font.color.rgb = RGBColor(0,0,0)
h.runs[0].font.size = Pt(18)
h.runs[0].bold = True

p = doc.add_paragraph('Datajiro · Alan Operasyonları')
p.alignment = WD_ALIGN_PARAGRAPH.CENTER
p.runs[0].font.size = Pt(10)
p.runs[0].font.color.rgb = RGBColor(80,80,80)

doc.add_paragraph()  # boşluk

# Rapor başlığı
h2 = doc.add_heading('POS CİHAZI İNAKTİFLİK RAPORU', level=2)
h2.alignment = WD_ALIGN_PARAGRAPH.CENTER
h2.runs[0].font.color.rgb = RGBColor(0,0,0)

# Tarih / referans bilgisi
info = doc.add_paragraph()
info.alignment = WD_ALIGN_PARAGRAPH.CENTER
run = info.add_run('Tarih: 08 Nisan 2026, Çarşamba     |     Ref: POS-INAKTİF-20260408')
run.font.size = Pt(9)
run.font.color.rgb = RGBColor(80,80,80)

doc.add_paragraph()  # boşluk

# Kapsam açıklaması
kapsam_p = doc.add_paragraph()
kapsam_p.add_run('Kapsam: ').bold = True
kapsam_p.add_run(
    'Son 30 gün içinde en az bir kez başarılı işlem kaydı bulunan POS cihazları incelenmiş; '
    'bu cihazlar arasından son 3 ve 7 günde başarılı işlem gerçekleştirmeyenler raporlanmıştır. '
    'Veri kaynağı: poslutaksi veritabanı – transaction tablosu.'
)
kapsam_p.runs[0].font.size = Pt(10)

doc.add_paragraph()

# ============================
# ÖZET TABLO
# ============================
summary_heading = doc.add_heading('GENEL ÖZET', level=3)
summary_heading.runs[0].font.color.rgb = RGBColor(0,0,0)

stbl = doc.add_table(rows=2, cols=3)
stbl.style = 'Table Grid'
headers = ['Toplam İnaktif Cihaz', 'Kritik (3–7 Gün)', 'Riskli (7+ Gün)']
values  = ['15', '2', '13']
sublbls = ['Son 3+ günde işlem yok', 'Acil haberleşme önerilir', 'Saha ziyareti gerekebilir']

for i, (h_txt, v_txt, s_txt) in enumerate(zip(headers, values, sublbls)):
    hcell = stbl.rows[0].cells[i]
    vcell = stbl.rows[1].cells[i]
    hp = hcell.paragraphs[0]
    hp.alignment = WD_ALIGN_PARAGRAPH.CENTER
    hr = hp.add_run(h_txt)
    hr.font.size = Pt(9)
    hr.bold = True
    hr.font.color.rgb = RGBColor(80,80,80)

    vp = vcell.paragraphs[0]
    vp.alignment = WD_ALIGN_PARAGRAPH.CENTER
    vr = vp.add_run(v_txt)
    vr.font.size = Pt(22)
    vr.bold = True

    sp = vcell.add_paragraph(s_txt)
    sp.alignment = WD_ALIGN_PARAGRAPH.CENTER
    sp.runs[0].font.size = Pt(8)
    sp.runs[0].font.color.rgb = RGBColor(120,120,120)

    set_cell_bg(hcell, 'D9D9D9')

doc.add_paragraph()

# ============================
# BÖLÜM 1: RİSKLİ (7+ GÜN)
# ============================
b1h = doc.add_heading('BÖLÜM 1 – Riskli: 7 Günden Fazladır İnaktif POS Cihazları (13 Cihaz)', level=3)
b1h.runs[0].font.color.rgb = RGBColor(0,0,0)
b1h.runs[0].font.size = Pt(11)

risky_data = [
    ('SALİH ALPTEKİN',  'PAV860043993', '12 Mar 2026, 23:37', '27 gün'),
    ('ALİ KOÇ',         'PAV860006821', '13 Mar 2026, 11:40', '26 gün'),
    ('AHMET SAGUN',     'PAV960000086', '13 Mar 2026, 14:57', '26 gün'),
    ('NACİ DÜZGÜN',     'PAV860009664', '14 Mar 2026, 13:54', '25 gün'),
    ('İSA ÖZCAN',       'PAV860045182', '16 Mar 2026, 15:50', '23 gün'),
    ('EROL MADEN',      'PAV960000214', '17 Mar 2026, 13:44', '22 gün'),
    ('MURAT DİLEK',     'PAV860011125', '17 Mar 2026, 06:08', '22 gün'),
    ('SADIK MADEN',     'PAV960000214', '17 Mar 2026, 08:36', '22 gün'),
    ('BURAK UZUN',      'PAV860053912', '19 Mar 2026, 10:17', '20 gün'),
    ('MERAL MUTLU',     'PAV860047853', '23 Mar 2026, 17:28', '16 gün'),
    ('KADİR KÖSE',      'PAV860008019', '23 Mar 2026, 12:25', '16 gün'),
    ('İLYAS ZANCO',     'PAV860007205', '24 Mar 2026, 12:16', '15 gün'),
    ('Rojan Ağın',      'PAV860015064', '25 Mar 2026, 21:32', '14 gün'),
]

tbl1 = doc.add_table(rows=1+len(risky_data), cols=5)
tbl1.style = 'Table Grid'

col_headers = ['#', 'Şoför Adı', 'POS Seri No', 'Son Başarılı İşlem', 'İnaktiflik']
for j, ch in enumerate(col_headers):
    cell = tbl1.rows[0].cells[j]
    cell.paragraphs[0].alignment = WD_ALIGN_PARAGRAPH.CENTER
    r = cell.paragraphs[0].add_run(ch)
    r.bold = True
    r.font.size = Pt(9)
    set_cell_bg(cell, 'D9D9D9')

for i, (sofor, seri, tarih, gun) in enumerate(risky_data, 1):
    row = tbl1.rows[i]
    data = [str(i), sofor, seri, tarih, gun]
    for j, d in enumerate(data):
        cell = row.cells[j]
        p = cell.paragraphs[0]
        p.alignment = WD_ALIGN_PARAGRAPH.CENTER if j != 1 else WD_ALIGN_PARAGRAPH.LEFT
        r = p.add_run(d)
        r.font.size = Pt(9)
        if j == 1: r.bold = True
        if i % 2 == 0: set_cell_bg(cell, 'F2F2F2')

doc.add_paragraph()

# ============================
# BÖLÜM 2: KRİTİK (3–7 GÜN)
# ============================
b2h = doc.add_heading('BÖLÜM 2 – Kritik: 3–7 Gün Arası İnaktif POS Cihazları (2 Cihaz)', level=3)
b2h.runs[0].font.color.rgb = RGBColor(0,0,0)
b2h.runs[0].font.size = Pt(11)

critical_data = [
    ('HÜSEYİN ŞAHİN', 'PAV860030047', '02 Nis 2026, 19:33', '6 gün'),
    ('YAKUP ŞİMŞEK',  'PAV860046614', '02 Nis 2026, 16:28', '6 gün'),
]

tbl2 = doc.add_table(rows=1+len(critical_data), cols=5)
tbl2.style = 'Table Grid'

for j, ch in enumerate(col_headers):
    cell = tbl2.rows[0].cells[j]
    cell.paragraphs[0].alignment = WD_ALIGN_PARAGRAPH.CENTER
    r = cell.paragraphs[0].add_run(ch)
    r.bold = True
    r.font.size = Pt(9)
    set_cell_bg(cell, 'D9D9D9')

for i, (sofor, seri, tarih, gun) in enumerate(critical_data, 1):
    row = tbl2.rows[i]
    data = [str(i), sofor, seri, tarih, gun]
    for j, d in enumerate(data):
        cell = row.cells[j]
        p = cell.paragraphs[0]
        p.alignment = WD_ALIGN_PARAGRAPH.CENTER if j != 1 else WD_ALIGN_PARAGRAPH.LEFT
        r = p.add_run(d)
        r.font.size = Pt(9)
        if j == 1: r.bold = True
        if i % 2 == 0: set_cell_bg(cell, 'F2F2F2')

doc.add_paragraph()

# ============================
# NOTLAR
# ============================
doc.add_heading('NOTLAR VE AÇIKLAMALAR', level=3).runs[0].font.color.rgb = RGBColor(0,0,0)

notlar = [
    'Riskli (7+ Gün): Bu cihazlar uzun süredir inaktif olup saha ekibinin fiziksel ziyareti önerilmektedir.',
    'Kritik (3–7 Gün): Bu cihazlar kısa süre içinde inaktif hale gelmiş olup şoförle acil iletişime geçilmesi tavsiye edilir.',
    'Veri Kaynağı: poslutaksi veritabanı, transaction tablosu',
    'Kriter: pos_transaction_status = "success" AND type = "sale" AND son 30 gün içinde aktif cihazlar',
]
for n in notlar:
    p = doc.add_paragraph(style='List Bullet')
    p.add_run(n).font.size = Pt(9)

doc.add_paragraph()

# ============================
# İMZA ALANI
# ============================
imza_tbl = doc.add_table(rows=3, cols=2)
imza_tbl.style = 'Table Grid'

labels = [
    ('Raporu Hazırlayan:', 'Helin Turan – Datajiro Alan Operasyonları'),
    ('Rapor Tarihi:', '08 Nisan 2026'),
    ('Yetkili Onayı:', ''),
]
for i, (lbl, val) in enumerate(labels):
    lc = imza_tbl.rows[i].cells[0]
    vc = imza_tbl.rows[i].cells[1]
    lr = lc.paragraphs[0].add_run(lbl)
    lr.bold = True; lr.font.size = Pt(9)
    vr = vc.paragraphs[0].add_run(val)
    vr.font.size = Pt(9)

doc.add_paragraph()

# ============================
# GİZLİ UYARISI
# ============================
gizli = doc.add_paragraph()
gizli.alignment = WD_ALIGN_PARAGRAPH.CENTER
gr = gizli.add_run('⚠  GİZLİ – YALNIZCA YETKİLİ PERSONELE MAHSUSTUR  ⚠')
gr.font.size = Pt(8)
gr.font.color.rgb = RGBColor(120,120,120)

# ============================
# KAYDET
# ============================
output_path = r'C:\Users\helin\Downloads\POS_Inaktif_Raporu_08042026.docx'
doc.save(output_path)
print(f"\n✅ Word belgesi başarıyla oluşturuldu!")
print(f"📁 Konum: {output_path}")
