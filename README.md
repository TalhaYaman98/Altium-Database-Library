# Altium-Database-Library

**[English](#english)** | **[Türkçe](#turkce)**

![Altium Library Manager](docs/images/library_3d_en.png)

*Barbaros Robotic Lab.*

---

<a id="english"></a>

# English

An Excel-based **database library (DbLib)** for Altium Designer, together with **Altium Library Manager**,
the application that manages it. No database server is needed: each category consists of one Excel file,
one DbLib file and one SchLib/PcbLib pair.

## Contents

- [Folder structure](#en-folders)
- [Requirements](#en-requirements)
- [Installation](#en-install)
- [Adding the library to Altium](#en-altium)
- [Using the application](#en-usage)
- [Building your own library from scratch](#en-scratch)
- [Common situations](#en-faq)
- [Running from source and building the exe](#en-source)

---

<a id="en-folders"></a>

## Folder structure

```
Altium-Database-Library\
├─ Altium_Lib_Admin\            ← Library operations are done HERE (add, edit, delete)
│  ├─ Resistor.xls / Resistor.DbLib
│  ├─ Capacitor.xls / Capacitor.DbLib
│  ├─ Inductor.xls / Inductor.DbLib
│  ├─ Microcontrollers.xls / Microcontrollers.DbLib
│  ├─ Lib\                      ← One SchLib and one PcbLib per category
│  ├─ Backup\                   ← Automatic backups taken by the application
│  └─ islem_gecmisi.jsonl       ← History
├─ Altium_Lib_User\             ← The copy LOADED into Altium (the application transfers here)
├─ Altium_Library_Manager.zip   ← The application (exe)
└─ docs\images\                 ← Screenshots used in this file
```

**Why two folders?** While Altium is running it locks the Excel and library files it has loaded, so they
cannot be edited at that time. Therefore:

- Edits are made in the **Admin** folder. Do **not** load the files in the Admin folder into Altium.
- Altium uses only the copy in the **User** folder.
- The **⇨ Transfer to user folder** button in the application copies the library files from Admin to User.

---

<a id="en-requirements"></a>

## Requirements

| Requirement | Note |
|---|---|
| Windows 10 / 11 (64-bit) | |
| Altium Designer | To use the library |
| **Microsoft Access Database Engine (64-bit)** | Needed to read/write the Excel files. Altium reads Excel-based DbLibs with the same driver, so it is usually already installed on a computer where Altium can use DbLibs. |

Python does **not** need to be installed; the application carries its own Python.

### If Access Database Engine is not installed

The application detects this at startup and shows a warning. Download and install the **64-bit** version
(`AccessDatabaseEngine_X64.exe`) of **Microsoft Access Database Engine 2016 Redistributable** from
Microsoft's website. This installation requires administrator rights.

---

<a id="en-install"></a>

## Installation

The application needs no installer and **does not require administrator rights**.

1. Download the repository (**Code → Download ZIP**) or clone it:
   ```powershell
   git clone https://github.com/TalhaYaman98/Altium-Database-Library.git
   ```
2. Extract `Altium_Library_Manager.zip` somewhere in your own user folder
   (for example `Documents`, or inside the repository folder).
   > Do not extract it into `C:\Program Files`: that location requires administrator rights and the application cannot save its settings there.
3. Run `Altium_Library_Manager\Altium Library Manager.exe`.
   If you like, right-click → **Send to → Desktop (create shortcut)** to add a desktop shortcut.
4. On first launch Windows SmartScreen may say "Windows protected your PC":
   click **More info → Run anyway**.
5. Check the folder paths in the top bar:
   - **Admin folder:** `...\Altium-Database-Library\Altium_Lib_Admin`
   - **User folder:** `...\Altium-Database-Library\Altium_Lib_User`

   If there is a folder whose name ends with `Admin` next to the application's folder, it is selected
   automatically. Otherwise type the path or pick it with the **…** button. The chosen paths are remembered.
6. Press **⇨ Transfer to user folder** once. The DbLib files in the repository contain the paths of the
   computer the library was first created on; the transfer corrects them for your User folder.

---

<a id="en-altium"></a>

## Adding the library to Altium

1. In Altium open the **Components** panel → **☰** menu at the top right → **File-based Libraries Preferences…**
2. On the **Installed** tab choose **Install… → Install from file…**
3. Select the `.DbLib` files in the **`Altium_Lib_User`** folder (Resistor, Capacitor, Inductor, Microcontrollers…).
4. The parts appear in the Components panel under the category names; drag a part onto the schematic.
   The symbol, footprint, 3D model and the Excel parameters (Description, Volt, JlcPcb…) come with the part.

> Do not add the DbLibs in the Admin folder to Altium. If you already did, remove them and add the ones in the User folder.

---

<a id="en-usage"></a>

## Using the application

### Daily workflow

1. Add / edit / delete parts in the application (it works in the Admin folder and takes a backup before every operation).
2. Close Altium, or remove the libraries in use from Altium.
3. Press **⇨ Transfer to user folder**.
4. Open Altium; the changes are visible. (If Altium stayed open, refresh the library in the Components panel.)

### What does the transfer do?

![Transfer confirmation](docs/images/transfer_en.png)

- It copies the `*.xls` and `*.DbLib` files from Admin, plus the `*.SchLib` and `*.PcbLib` files in `Lib\`, to User.
  Before starting it lists the files to copy and how many will be overwritten, and asks for confirmation.
- It corrects the full paths inside the DbLibs so they point to the User folder; this way Altium never locks the Admin files.
- It does **not** copy the `Backup`, `History` and `Scripts` folders or the history file.
- If one of the files in the User folder is open (locked) in Altium, it says so and **changes no files**; no half copy is left behind.
- It does **not delete** files that exist in User but have no counterpart in Admin; it only lists them.

### Tabs

#### Library

![Library tab](docs/images/library_en.png)

Shows the parts of a category as a table (read-only), with search and a symbol / footprint preview (2D / 3D).
You can hide columns and reorder them by dragging; with **Columns → Change column order…** you can also change
the column order in the Excel file. Double-clicking a row opens the part in the editor.

#### Edit Part

![Edit Part tab](docs/images/editor_en.png)

Changes the Excel data, schematic symbol and footprint of the selected part. Create new parts, duplicate and
delete parts. **Add, delete and rename Excel columns**.

#### Designs

![Designs tab](docs/images/designs_en.png)

The symbols and footprints in the category library, and which parts use each of them.

#### Add Part from File

![Add Part from File tab](docs/images/import_en.png)

Adds parts from files downloaded from sites such as SnapEDA / Ultra Librarian (`.IntLib`, `.SchLib`, `.PcbLib`, `.zip`).
The symbol and footprint are not kept as separate files; they are **merged into the selected category's library**
and a row is added to the Excel file. It warns if the same symbol, footprint or part already exists in another category.

#### History

![History tab](docs/images/history_en.png)

All operations performed (add, update, delete, category, transfer). **↶ Restore the state before this action**
restores an operation from its backup. **Clear history…** deletes the history (and optionally the backups).

### Menus

- **Category → New Category…**: Creates the Excel, DbLib, SchLib and PcbLib files for a new category.
- **Category → Open library folder**: Opens the Admin folder in Windows Explorer.
- **View → Theme**: Altium (default), Light, Dark, Navy, Graphite, Midnight Black, Forest, Beige, Ice Blue.
- **View → Themed title bar**: When off, the standard Windows title bar is used.
- **View → Dil / Language**: Türkçe / English.

### Backups and history

- Before every operation that changes library files, the affected files are backed up under `Altium_Lib_Admin\Backup\`.
- Even if `islem_gecmisi.jsonl`, `Backup\`, or `ayarlar.ini`, `categories.json` and `cache\` in the application folder
  are deleted, the application keeps working; whatever is needed is recreated.
  Only operations whose backups were deleted can no longer be undone.

---

<a id="en-scratch"></a>

## Building your own library from scratch

You do not need the library in this repository to use the application:

1. Create an empty folder (for example `D:\MyLibrary\Lib_Admin`) and type it into the **Admin folder** box in the top bar.
   If the folder does not exist, the application offers to create it.
2. Create a category with **Category → New Category…** (name and Excel columns, e.g. `Manufacturer, Footprint, JlcPcb`).
   Using its bundled empty SchLib/PcbLib templates, the application creates the category's Excel, DbLib, SchLib and PcbLib files.
   If you try to add a part while there are no categories, the application first offers to create one.
3. Add parts with **Add Part from File**.
4. Choose a **User folder** (e.g. `D:\MyLibrary\Lib_User`; it cannot be inside Admin) and press **⇨ Transfer to user folder**.
5. Add the DbLibs in the User folder to Altium.

---

<a id="en-faq"></a>

## Common situations

**"These files are open in another program" warning (during transfer)**
Altium is using the files in the User folder. Close Altium or remove the libraries from the Components panel,
then transfer again. No file has been changed in this case.

**"Excel driver not found" warning**
Microsoft Access Database Engine (64-bit) is not installed; see [Requirements](#en-requirements).

**I moved the library folder somewhere else**
Update the Admin / User paths in the application and press **⇨ Transfer to user folder** once. Then re-add the
DbLibs from the new location in Altium.

**A category appears twice in Altium (`Category$` and `Category`)**
This is caused by an extra defined name the ACE driver adds to the Excel file. The application removes it
automatically when creating a category, when rewriting the Excel file and during transfer; a single transfer is enough.

**The application showed an unexpected error**
The details are written to `hata.log` in the application folder.

---

<a id="en-source"></a>

## Running from source and building the exe

The source code is in `Altium_Library_Manager\Kaynak\`.

Required packages (Python 3.9, 64-bit):

```powershell
pip install PyQt5 pyodbc olefile numpy PyOpenGL gmsh pyinstaller
```

Run from source:

```powershell
python Altium_Library_Manager\Kaynak\main.py
```

Build the exe (output is written one level above `Kaynak`; the existing `ayarlar.ini` and other user files are not touched):

```powershell
python Altium_Library_Manager\Kaynak\build_exe.py
```

Tests are under `Kaynak\tests\` and run only on temporary copies; they never write to the real library files.

---
---

<a id="turkce"></a>

# Türkçe

![Altium Library Manager](docs/images/library_3d_tr.png)

Altium Designer için Excel tabanlı bir **veritabanı kütüphanesi (DbLib)** ve bu kütüphaneyi yöneten
**Altium Library Manager** uygulaması. Veritabanı sunucusu gerekmez: her kategori bir Excel dosyası,
bir DbLib dosyası ve bir SchLib/PcbLib çiftinden oluşur.

## İçindekiler

- [Klasör yapısı](#tr-klasor)
- [Gereksinimler](#tr-gereksinimler)
- [Kurulum](#tr-kurulum)
- [Kütüphaneyi Altium'a ekleme](#tr-altium)
- [Uygulamanın kullanımı](#tr-kullanim)
- [Kendi kütüphaneni sıfırdan oluşturma](#tr-sifirdan)
- [Sık karşılaşılan durumlar](#tr-sss)
- [Kaynak koddan çalıştırma ve exe oluşturma](#tr-kaynak)

---

<a id="tr-klasor"></a>

## Klasör yapısı

```
Altium-Database-Library\
├─ Altium_Lib_Admin\            ← Kütüphane işlemleri BURADA yapılır (ekleme, düzenleme, silme)
│  ├─ Resistor.xls / Resistor.DbLib
│  ├─ Capacitor.xls / Capacitor.DbLib
│  ├─ Inductor.xls / Inductor.DbLib
│  ├─ Microcontrollers.xls / Microcontrollers.DbLib
│  ├─ Lib\                      ← Kategori başına bir SchLib ve bir PcbLib
│  ├─ Backup\                   ← Uygulamanın aldığı otomatik yedekler
│  └─ islem_gecmisi.jsonl       ← İşlem geçmişi
├─ Altium_Lib_User\             ← Altium'a YÜKLENEN kopya (uygulama buraya aktarır)
├─ Altium_Library_Manager.zip   ← Uygulama (exe)
└─ docs\images\                 ← Bu dosyadaki ekran görüntüleri
```

**Neden iki klasör var?** Altium açıkken yüklediği Excel ve kütüphane dosyalarını kilitler; bu dosyalar
o sırada düzenlenemez. Bu yüzden:

- Düzenlemeler **Admin** klasöründe yapılır. Admin klasöründeki dosyaları Altium'a **yükleme**.
- Altium yalnızca **User** klasöründeki kopyayı kullanır.
- Uygulamadaki **⇨ User klasörüne aktar** düğmesi Admin'deki kütüphane dosyalarını User'a kopyalar.

---

<a id="tr-gereksinimler"></a>

## Gereksinimler

| Gereksinim | Not |
|---|---|
| Windows 10 / 11 (64 bit) | |
| Altium Designer | Kütüphaneyi kullanmak için |
| **Microsoft Access Database Engine (64 bit)** | Excel dosyalarını okumak/yazmak için gerekli. Altium da Excel tabanlı DbLib'leri bu sürücüyle okuduğundan, Altium'da DbLib kullanabilen bir bilgisayarda genellikle zaten kuruludur. |

Python kurulu olmasına **gerek yoktur**; uygulama kendi Python'unu içinde taşır.

### Access Database Engine kurulu değilse

Uygulama açılışta bunu fark eder ve uyarı verir. Microsoft'un sitesinden
**Microsoft Access Database Engine 2016 Redistributable** paketinin **64 bit** sürümünü
(`AccessDatabaseEngine_X64.exe`) indirip kur. Bu kurulum yönetici izni ister.

---

<a id="tr-kurulum"></a>

## Kurulum

Uygulama kurulum gerektirmez ve **yönetici izni istemez**.

1. Depoyu indir (**Code → Download ZIP**) ya da klonla:
   ```powershell
   git clone https://github.com/TalhaYaman98/Altium-Database-Library.git
   ```
2. `Altium_Library_Manager.zip` dosyasını kendi kullanıcı klasöründe bir yere aç
   (örneğin `Belgeler` ya da depo klasörünün içi).
   > `C:\Program Files` içine açma: orası yönetici izni ister ve uygulama ayarlarını kaydedemez.
3. `Altium_Library_Manager\Altium Library Manager.exe` dosyasını çalıştır.
   İstersen sağ tık → **Gönder → Masaüstü (kısayol oluştur)** ile masaüstüne kısayol ekle.
4. İlk açılışta Windows SmartScreen "Windows bilgisayarınızı korudu" diyebilir:
   **Ek bilgi → Yine de çalıştır**.
5. Üst bardaki klasör yollarını kontrol et:
   - **Admin klasörü:** `...\Altium-Database-Library\Altium_Lib_Admin`
   - **User klasörü:** `...\Altium-Database-Library\Altium_Lib_User`

   Uygulama, kendi klasörünün yanında adı `Admin` ile biten bir klasör varsa onu kendiliğinden seçer.
   Değilse yolu yaz ya da **…** düğmesiyle seç. Seçtiğin yollar hatırlanır.
6. **⇨ User klasörüne aktar** düğmesine bir kez bas. Depodaki DbLib dosyalarında kütüphanenin ilk
   oluşturulduğu bilgisayarın yolları yazılıdır; aktarım bu yolları senin User klasörüne göre düzeltir.

---

<a id="tr-altium"></a>

## Kütüphaneyi Altium'a ekleme

1. Altium'da **Components** panelini aç → sağ üstteki **☰** menüsü → **File-based Libraries Preferences…**
2. **Installed** sekmesinde **Install… → Install from file…**
3. **`Altium_Lib_User`** klasöründeki `.DbLib` dosyalarını seç (Resistor, Capacitor, Inductor, Microcontrollers…).
4. Parçalar Components panelinde kategori adlarıyla görünür; parçayı şematiğe sürükle.
   Sembol, footprint, 3B model ve Excel'deki parametreler (Description, Volt, JlcPcb…) parçayla birlikte gelir.

> Admin klasöründeki DbLib'leri Altium'a ekleme. Ekliysen kaldırıp User klasöründekileri ekle.

---

<a id="tr-kullanim"></a>

## Uygulamanın kullanımı

### Günlük çalışma düzeni

1. Uygulamada parçaları ekle / düzenle / sil (Admin klasöründe çalışır, her işlemden önce yedek alır).
2. Altium'u kapat ya da kullanılan kütüphaneleri Altium'dan kaldır.
3. **⇨ User klasörüne aktar** düğmesine bas.
4. Altium'u aç; değişiklikler görünür. (Altium açık kaldıysa Components panelinde kütüphaneyi yenile.)

### Aktarım neleri yapar?

![Aktarım onayı](docs/images/transfer_tr.png)

- Admin'deki `*.xls` ve `*.DbLib` dosyalarını, ayrıca `Lib\` içindeki `*.SchLib` ve `*.PcbLib` dosyalarını User'a kopyalar.
  Başlamadan önce kopyalanacak dosyaları ve üzerine yazılacak dosya sayısını gösterip onay ister.
- DbLib içindeki tam yolları User klasörünü gösterecek şekilde düzeltir; böylece Altium hiçbir zaman Admin dosyalarını kilitlemez.
- `Backup`, `History`, `Scripts` klasörlerini ve işlem geçmişini **kopyalamaz**.
- User klasöründeki dosyalardan biri Altium'da açıksa (kilitliyse) bunu söyler ve **hiçbir dosyayı değiştirmez**; yarım kopya oluşmaz.
- User'da olup Admin'de karşılığı olmayan dosyaları **silmez**, yalnızca listeler.

### Sekmeler

#### Kütüphane

![Kütüphane sekmesi](docs/images/library_tr.png)

Kategorideki parçaları tablo halinde gösterir (salt okunur). Arama, sembol ve footprint önizlemesi (2B / 3B).
Kolonları gizleyebilir, sürükleyerek sıralayabilirsin; **Kolonlar → Kolon sırasını değiştir…** ile istersen
Excel'deki kolon sırasını da değiştirebilirsin. Bir satıra çift tıklayınca parça düzenleme ekranında açılır.

#### Parça Düzenle

![Parça Düzenle sekmesi](docs/images/editor_tr.png)

Seçili parçanın Excel bilgilerini, şematik sembolünü ve footprint'ini değiştirir. Yeni parça oluşturma,
parça kopyalama ve silme. Excel'e **kolon ekleme, silme, yeniden adlandırma**.

#### Tasarımlar

![Tasarımlar sekmesi](docs/images/designs_tr.png)

Kategori kütüphanesindeki semboller ve footprint'ler; hangilerinin hangi parçalar tarafından kullanıldığı.

#### Dosyadan Parça Ekle

![Dosyadan Parça Ekle sekmesi](docs/images/import_tr.png)

SnapEDA / Ultra Librarian vb. sitelerden indirilen dosyalardan (`.IntLib`, `.SchLib`, `.PcbLib`, `.zip`) parça ekler.
Sembol ve footprint ayrı dosyalar olarak tutulmaz; seçilen **kategorinin kütüphanesine birleştirilir** ve Excel'e
bir satır eklenir. Aynı sembol, footprint ya da parça başka bir kategoride zaten varsa uyarır.

#### İşlem Geçmişi

![İşlem Geçmişi sekmesi](docs/images/history_tr.png)

Yapılan tüm işlemler (ekleme, güncelleme, silme, kategori, aktarım). **↶ Bu işlemden önceki hale dön** ile işlem
yedekten geri alınır. **Geçmişi temizle…** ile geçmiş (istersen yedekler de) silinir.

### Menüler

- **Kategori → Yeni Kategori…**: Yeni bir kategori için Excel, DbLib, SchLib ve PcbLib dosyalarını oluşturur.
- **Kategori → Kütüphane klasörünü aç**: Admin klasörünü Windows Gezgini'nde açar.
- **Görünüm → Tema**: Altium (varsayılan), Açık, Koyu, Lacivert, Grafit, Gece Siyahı, Orman, Bej, Buz Mavisi.
- **Görünüm → Temaya uyan başlık çubuğu**: Kapalıyken Windows'un kendi başlık çubuğu kullanılır.
- **Görünüm → Dil / Language**: Türkçe / English.

### Yedekler ve geçmiş

- Kütüphane dosyalarını değiştiren her işlemden önce ilgili dosyalar `Altium_Lib_Admin\Backup\` altına yedeklenir.
- `islem_gecmisi.jsonl`, `Backup\`, uygulama klasöründeki `ayarlar.ini`, `categories.json` ve `cache\`
  silinse de uygulama çalışmaya devam eder; gerekenler yeniden oluşturulur.
  Silinen yedeklere ait işlemler yalnızca geri alınamaz.

---

<a id="tr-sifirdan"></a>

## Kendi kütüphaneni sıfırdan oluşturma

Uygulamayı kullanmak için bu depodaki kütüphaneye ihtiyacın yok:

1. Boş bir klasör oluştur (örneğin `D:\Kutuphanem\Lib_Admin`) ve üst bardaki **Admin klasörü** kutusuna yaz.
   Klasör yoksa uygulama oluşturmayı teklif eder.
2. **Kategori → Yeni Kategori…** ile kategori oluştur (ad ve Excel kolonları, örn. `Manufacturer, Footprint, JlcPcb`).
   Uygulama boş SchLib/PcbLib şablonlarıyla kategorinin Excel, DbLib, SchLib ve PcbLib dosyalarını oluşturur.
   Hiç kategori yokken parça eklemeye çalışırsan uygulama önce kategori oluşturmayı önerir.
3. **Dosyadan Parça Ekle** ile parçaları ekle.
4. **User klasörü** seç (örn. `D:\Kutuphanem\Lib_User`; Admin'in içinde olamaz) ve **⇨ User klasörüne aktar**.
5. Altium'a User klasöründeki DbLib'leri ekle.

---

<a id="tr-sss"></a>

## Sık karşılaşılan durumlar

**"Şu dosyalar başka bir programda açık" uyarısı (aktarımda)**
Altium User klasöründeki dosyaları kullanıyor. Altium'u kapat ya da kütüphaneleri Components panelinden kaldır,
sonra tekrar aktar. Bu durumda hiçbir dosya değiştirilmemiştir.

**"Excel sürücüsü bulunamadı" uyarısı**
Microsoft Access Database Engine (64 bit) kurulu değil; [Gereksinimler](#tr-gereksinimler) bölümüne bak.

**Kütüphane klasörünü başka bir yere taşıdım**
Uygulamada Admin / User yollarını güncelle ve bir kez **⇨ User klasörüne aktar**'a bas. Sonra Altium'da
DbLib'leri yeni yerden yeniden ekle.

**Altium'da bir kategori iki kez görünüyor (`Kategori$` ve `Kategori`)**
Excel'e ACE sürücüsünün eklediği fazladan bir tanımlı addan kaynaklanır. Uygulama bu adı kategori oluştururken,
Excel'i yeniden yazarken ve aktarım sırasında kendiliğinden kaldırır; bir kez aktarım yapman yeterli.

**Uygulama beklenmedik bir hata verdi**
Ayrıntılar uygulama klasöründeki `hata.log` dosyasına yazılır.

---

<a id="tr-kaynak"></a>

## Kaynak koddan çalıştırma ve exe oluşturma

Kaynak kod `Altium_Library_Manager\Kaynak\` klasöründedir.

Gerekli paketler (Python 3.9, 64 bit):

```powershell
pip install PyQt5 pyodbc olefile numpy PyOpenGL gmsh pyinstaller
```

Kaynaktan çalıştırma:

```powershell
python Altium_Library_Manager\Kaynak\main.py
```

Exe oluşturma (çıktı `Kaynak` klasörünün bir üstüne yazılır; mevcut `ayarlar.ini` ve diğer kullanıcı dosyalarına dokunulmaz):

```powershell
python Altium_Library_Manager\Kaynak\build_exe.py
```

Testler `Kaynak\tests\` altındadır ve yalnızca geçici kopyalar üzerinde çalışır; gerçek kütüphane dosyalarına yazmaz.
