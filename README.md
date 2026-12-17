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
│  ├─ Diode.xls / Diode.DbLib
│  ├─ Transistor.xls / Transistor.DbLib
│  ├─ IC.xls / IC.DbLib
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
- While it is running, the application copies the files changed in Admin to User **automatically**.
  The **⇨ Transfer to user folder** button does the same by hand.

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
   After this first transfer, changes are transferred automatically.

---

<a id="en-altium"></a>

## Adding the library to Altium

1. In Altium open the **Components** panel → **☰** menu at the top right → **File-based Libraries Preferences…**
2. On the **Installed** tab choose **Install… → Install from file…**
3. Select the `.DbLib` files in the **`Altium_Lib_User`** folder (Resistor, Capacitor, Inductor, Diode, Transistor, IC, Microcontrollers).
4. The parts appear in the Components panel under the category names; drag a part onto the schematic.
   The symbol, footprint, 3D model and the Excel parameters (Description, Volt, JlcPcb…) come with the part.

> Do not add the DbLibs in the Admin folder to Altium. If you already did, remove them and add the ones in the User folder.

---

<a id="en-usage"></a>

## Using the application

### Daily workflow

1. Add / edit / delete parts in the application (it works in the Admin folder and takes a backup before every operation).
2. The change is transferred to the User folder by itself within 5-10 seconds.
3. If Altium is using the file, the transfer waits. Close Altium, or remove the library in use from Altium;
   the transfer then runs by itself.
4. Open Altium; the changes are visible. (If Altium stayed open, refresh the library in the Components panel.)

### Automatic transfer

The application checks the Admin folder every 5 seconds while it is open and transfers only the files that changed.
The box to the right of the tabs shows the status:

| Box | Meaning |
|---|---|
| ✓ **Last transfer: date time** (green) | The User folder is up to date. |
| ⚠ **Transfer pending: …** (amber) | Admin has changed but the files are not transferred yet. If a file is open in another program its name is shown; hover over the box for details. |
| ✗ (red) | The User folder was not found or could not be checked. |

![Transfer pending](docs/images/auto_wait_en.png)

- To pause it, for example while experimenting, untick **Category → Automatic transfer (admin → user)**.
  The box keeps showing that a transfer is pending.
- A change made directly in the User folder is overwritten the next time the same file changes in Admin. Always edit in Admin,
  and do not keep your own files in the User folder.
- `aktarim.json` in the User folder stores the state of the last transfer. It can be deleted safely.

### What does the transfer do?

![Transfer confirmation](docs/images/transfer_en.png)

- It copies the `*.xls` and `*.DbLib` files from Admin, plus the `*.SchLib` and `*.PcbLib` files in `Lib\`, to User.
  The button copies all of them, after listing the files and asking for confirmation; the automatic transfer copies only the changed ones.
- It corrects the full paths inside the DbLibs so they point to the User folder; this way Altium never locks the Admin files.
- It does **not** copy the `Backup`, `History` and `Scripts` folders or the history file.
- If one of the files to be replaced is open (locked) in Altium, it says so and **changes no files**.
- **User is kept identical to Admin:** files that exist in User but not in Admin are removed. They are not deleted permanently;
  they are moved to `Altium_Lib_Admin\Backup\<date>_user_fazla\`. If the User folder already contains such files the first time,
  the application lists them and asks for confirmation once; after that, new extra files are removed automatically.
  `History` folders and temporary or system files are left alone.

### Tabs

#### Library

Read-only viewer for the library files. First choose the **file type**, then the file in the list on the left:

| File type | Shows |
|---|---|
| **DbLib** (default) | The part table as seen in Altium. **Connection details** shows the linked files, paths and field mappings. |
| **SchLib** | Symbols: description, pin count and the parts that use them. |
| **PcbLib** | Footprints: pads, size, 3D model and the parts that use them. |
| **Excel** | The whole Excel table, including hidden columns. |
| **Missing** | Everything that is missing or wrong, in all files. |

![Library tab, DbLib](docs/images/library_en.png)

SchLib and PcbLib open with **All**, so every symbol or footprint is in one table. A footprint used in several
categories shows all of them, and the **Status** column tells if the same name also exists in another file.

![Library tab, all footprints](docs/images/library_pcb_en.png)

- **Open file…** views a DbLib, SchLib, PcbLib, IntLib or Excel file from any other folder. It is not added to the library and not changed.
- You can search, hide columns and reorder them by dragging; with **Columns → Change column order…** you can also change
  the column order in the Excel file.
- Double-clicking a part opens it in the editor; double-clicking a symbol or footprint opens it in the Designs tab.

**Missing items** are coloured in the tables and listed under **Missing**:

- **Red** (causes a problem in Altium): no symbol or footprint assigned, the assigned name is not in the library,
  a library file was not found, or the part number is empty or repeated.
- **Amber**: empty Excel columns.

![Missing items](docs/images/issues_en.png)

#### Edit Part

![Edit Part tab](docs/images/editor_en.png)

Changes the Excel data, schematic symbol and footprint of the selected part. Create new parts, duplicate and
delete parts. **Add, delete and rename Excel columns**.

The symbol and footprint names can be anything you like. When the part is saved, the footprint link stored inside the
symbol (SchLib) is set to the chosen footprint, so the names also match when the SchLib is opened directly in Altium.

**Adding a 3D model (STEP) to a footprint**

![3D model window](docs/images/model3d_en.png)

If the footprint has no 3D model, **Add 3D model…** in the *Footprint* section adds one from a `.step` / `.stp` file.
For a footprint that already has a model the button is **Edit 3D model…**; use it to move, replace or remove the model.

1. Choose the file with **Choose STEP file…**. The model is placed on the pads automatically.
2. Check it in the preview. If needed, correct the rotation and offset by hand.
3. Press **Save**. A backup is taken, the model is written to the PcbLib and the operation appears in the history as **3D Model**.

> Always check the pin 1 direction: on parts whose two ends look the same (QFP, SOIC, 0805…) a model that is turned by
> 180° cannot be detected automatically.

- If other parts use the same footprint, the application lists them and asks first; the model changes for all of them.
- For a new part, or a footprint just taken from a file, the button is **Apply**: the model is written together with the part
  when you press **Save** in the Edit Part tab.

#### Designs

![Designs tab](docs/images/designs_en.png)

The symbols and footprints in the category library, and which parts use each of them.

#### Add Part from File

![Add Part from File tab](docs/images/import_en.png)

Adds parts from files downloaded from sites such as SnapEDA / Ultra Librarian (`.IntLib`, `.SchLib`, `.PcbLib`, `.zip`).
The symbol and footprint are not kept as separate files; they are **merged into the selected category's library**
and a row is added to the Excel file. It warns if the same symbol, footprint or part already exists in another category.
You can change the symbol and footprint names before saving. **Clear** empties the file list and the whole form on the right.

#### History

![History tab](docs/images/history_en.png)

All operations performed (add, update, delete, 3D model, category, transfer) and **who performed them**, filterable by action, category and user.
**↶ Restore the state before this action** restores an operation from its backup.
**Clear history…** deletes the history (and optionally the backups).

The user name is taken from the Windows session, so on shared systems such as VMware Horizon each person appears
under their own account. The displayed name can be changed with **User → Change display name…**; the Windows account
and computer name are always recorded as well.

> Several people can use the same Admin folder, but there is no locking: if two people edit the same part at the
> same time, the last one to save wins.

### Menus

- **Category → New Category…**: Creates the Excel, DbLib, SchLib and PcbLib files for a new category.
- **Category → Open library folder**: Opens the Admin folder in Windows Explorer.
- **Category → Automatic transfer (admin → user)**: Turns the automatic transfer on or off.
- **View → Theme**: Altium (default), Light, Dark, Navy, Graphite, Midnight Black, Forest, Beige, Ice Blue.
- **View → Themed title bar**: When off, the standard Windows title bar is used.
- **View → Dil / Language**: Türkçe / English.
- **User → Change display name…**: The name written to the history.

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
4. Choose an empty **User folder** (e.g. `D:\MyLibrary\Lib_User`; it cannot be inside Admin) and press **⇨ Transfer to user folder**.
5. Add the DbLibs in the User folder to Altium.

---

<a id="en-faq"></a>

## Common situations

**The box says "Transfer pending … is open", or "These files are open in another program" is shown**
Altium (or Excel) is using the files in the User folder. Close Altium or remove the libraries from the Components panel;
the automatic transfer then runs by itself. No file has been changed in this case.

**"Excel driver not found" warning**
Microsoft Access Database Engine (64-bit) is not installed; see [Requirements](#en-requirements).

**I moved the library folder somewhere else**
Update the Admin / User paths in the application and press **⇨ Transfer to user folder** once. Then re-add the
DbLibs from the new location in Altium.

**I added a 3D model but Altium does not show it**
Check that the operation is in the **History** tab as **3D Model** and that the box on the right says **Last transfer**.
Then refresh the library in Altium. Footprints already placed on a PCB must be updated from the library separately.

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
│  ├─ Diode.xls / Diode.DbLib
│  ├─ Transistor.xls / Transistor.DbLib
│  ├─ IC.xls / IC.DbLib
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
- Uygulama açıkken Admin'de değişen dosyaları User'a **kendiliğinden** kopyalar.
  **⇨ User klasörüne aktar** düğmesi aynı işi elle yapar.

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
   Bu ilk aktarımdan sonra değişiklikler otomatik aktarılır.

---

<a id="tr-altium"></a>

## Kütüphaneyi Altium'a ekleme

1. Altium'da **Components** panelini aç → sağ üstteki **☰** menüsü → **File-based Libraries Preferences…**
2. **Installed** sekmesinde **Install… → Install from file…**
3. **`Altium_Lib_User`** klasöründeki `.DbLib` dosyalarını seç (Resistor, Capacitor, Inductor, Diode, Transistor, IC, Microcontrollers).
4. Parçalar Components panelinde kategori adlarıyla görünür; parçayı şematiğe sürükle.
   Sembol, footprint, 3B model ve Excel'deki parametreler (Description, Volt, JlcPcb…) parçayla birlikte gelir.

> Admin klasöründeki DbLib'leri Altium'a ekleme. Ekliysen kaldırıp User klasöründekileri ekle.

---

<a id="tr-kullanim"></a>

## Uygulamanın kullanımı

### Günlük çalışma düzeni

1. Uygulamada parçaları ekle / düzenle / sil (Admin klasöründe çalışır, her işlemden önce yedek alır).
2. Değişiklik 5-10 saniye içinde User klasörüne kendiliğinden aktarılır.
3. Dosyayı Altium kullanıyorsa aktarım bekler. Altium'u kapat ya da kullanılan kütüphaneyi Altium'dan kaldır;
   aktarım kendiliğinden yapılır.
4. Altium'u aç; değişiklikler görünür. (Altium açık kaldıysa Components panelinde kütüphaneyi yenile.)

### Otomatik aktarım

Uygulama açıkken Admin klasörünü 5 saniyede bir kontrol eder ve yalnızca değişen dosyaları aktarır.
Sekmelerin sağındaki kutu durumu gösterir:

| Kutu | Anlamı |
|---|---|
| ✓ **Son aktarım: tarih saat** (yeşil) | User klasörü güncel. |
| ⚠ **Aktarım var: …** (sarı) | Admin değişti ama dosyalar henüz aktarılmadı. Dosya başka bir programda açıksa adı yazar; ayrıntı için kutunun üzerine gel. |
| ✗ (kırmızı) | User klasörü bulunamadı ya da kontrol edilemedi. |

![Bekleyen aktarım](docs/images/auto_wait_tr.png)

- Deneme yaparken durdurmak istersen **Kategori → Otomatik aktarım (admin → user)** işaretini kaldır.
  Kutu, bekleyen aktarım olduğunu göstermeye devam eder.
- User klasöründe doğrudan yapılan değişikliğin üzerine, aynı dosya Admin'de değiştiğinde yazılır. Düzenlemeyi hep Admin'de yap,
  User klasöründe kendi dosyalarını tutma.
- User klasöründeki `aktarim.json` son aktarımın durumunu tutar; silinmesi sorun olmaz.

### Aktarım neleri yapar?

![Aktarım onayı](docs/images/transfer_tr.png)

- Admin'deki `*.xls` ve `*.DbLib` dosyalarını, ayrıca `Lib\` içindeki `*.SchLib` ve `*.PcbLib` dosyalarını User'a kopyalar.
  Düğme, dosyaları listeleyip onay aldıktan sonra hepsini kopyalar; otomatik aktarım yalnızca değişenleri kopyalar.
- DbLib içindeki tam yolları User klasörünü gösterecek şekilde düzeltir; böylece Altium hiçbir zaman Admin dosyalarını kilitlemez.
- `Backup`, `History`, `Scripts` klasörlerini ve işlem geçmişini **kopyalamaz**.
- Üzerine yazılacak dosyalardan biri Altium'da açıksa (kilitliyse) bunu söyler ve **hiçbir dosyayı değiştirmez**.
- **User, Admin ile aynı tutulur:** User'da olup Admin'de olmayan dosyalar kaldırılır. Kalıcı silinmez,
  `Altium_Lib_Admin\Backup\<tarih>_user_fazla\` klasörüne taşınır. User klasöründe ilk seferde böyle dosyalar varsa
  uygulama bunları listeler ve bir kez onay ister; sonrasında yeni fazla dosyalar kendiliğinden kaldırılır.
  `History` klasörlerine, geçici dosyalara ve sistem dosyalarına dokunulmaz.

### Sekmeler

#### Kütüphane

Kütüphane dosyalarının salt okunur görüntüleyicisi. Önce **dosya tipini**, sonra soldaki listeden dosyayı seç:

| Dosya tipi | Ne gösterir |
|---|---|
| **DbLib** (varsayılan) | Altium'da görünen parça tablosu. **Bağlantı ayrıntıları** bağlı dosyaları, yolları ve alan eşlemelerini gösterir. |
| **SchLib** | Semboller: açıklama, pin sayısı ve kullanan parçalar. |
| **PcbLib** | Footprint'ler: ped sayısı, boyut, 3D model ve kullanan parçalar. |
| **Excel** | Gizli kolonlar dahil Excel tablosunun tamamı. |
| **Eksikler** | Bütün dosyalardaki eksik ve hatalar. |

![Kütüphane sekmesi, DbLib](docs/images/library_tr.png)

SchLib ve PcbLib **Tümü** ile açılır; bütün semboller ya da footprint'ler tek tabloda görünür. Birden çok kategoride
kullanılan footprint'te hepsi yazar; aynı ad başka bir dosyada da varsa **Durum** kolonunda belirtilir.

![Kütüphane sekmesi, bütün footprint'ler](docs/images/library_pcb_tr.png)

- **Dosya aç…** başka bir klasördeki DbLib, SchLib, PcbLib, IntLib ya da Excel dosyasını görüntüler. Dosya kütüphaneye eklenmez ve değiştirilmez.
- Arama yapabilir, kolonları gizleyebilir, sürükleyerek sıralayabilirsin; **Kolonlar → Kolon sırasını değiştir…** ile istersen
  Excel'deki kolon sırasını da değiştirebilirsin.
- Parçaya çift tıklayınca düzenleme ekranında, sembol ya da footprint'e çift tıklayınca Tasarımlar sekmesinde açılır.

**Eksikler** tablolarda renkli gösterilir ve **Eksikler** altında listelenir:

- **Kırmızı** (Altium'da sorun çıkarır): sembol ya da footprint atanmamış, atanan ad kütüphanede yok,
  kütüphane dosyası bulunamadı, parça numarası boş ya da tekrar ediyor.
- **Sarı**: Excel'de boş kolonlar.

![Eksikler](docs/images/issues_tr.png)

#### Parça Düzenle

![Parça Düzenle sekmesi](docs/images/editor_tr.png)

Seçili parçanın Excel bilgilerini, şematik sembolünü ve footprint'ini değiştirir. Yeni parça oluşturma,
parça kopyalama ve silme. Excel'e **kolon ekleme, silme, yeniden adlandırma**.

Sembol ve footprint adlarını dilediğin gibi yazabilirsin. Parça kaydedilirken sembolün içindeki (SchLib) footprint bağlantısı
seçilen footprint'e göre ayarlanır; SchLib doğrudan Altium'da açıldığında da adlar eşleşir.

**Footprint'e 3D model (STEP) ekleme**

![3D model penceresi](docs/images/model3d_tr.png)

Footprint'in 3D modeli yoksa *Footprint* bölümündeki **3D model ekle…** ile `.step` / `.stp` dosyasından eklenir.
Modeli olan footprint'te düğme **3D modeli düzenle…** olur; modelin yerini düzeltmek, değiştirmek ya da kaldırmak için kullanılır.

1. **STEP dosyası seç…** ile dosyayı seç. Model pedlere otomatik yerleştirilir.
2. Önizlemede kontrol et. Gerekirse dönüşü ve kaydırmayı elle düzelt.
3. **Kaydet**'e bas. Yedek alınır, model PcbLib'e yazılır ve işlem geçmişte **3D Model** adıyla görünür.

> Pin 1 yönünü mutlaka kontrol et: iki ucu aynı görünen parçalarda (QFP, SOIC, 0805…) modelin 180° ters durduğu
> otomatik anlaşılamaz.

- Aynı footprint'i başka parçalar da kullanıyorsa uygulama bunları listeleyip önce sorar; model hepsinde değişir.
- Yeni parçada ya da dosyadan yeni alınan footprint'te düğme **Uygula** olur: model, Parça Düzenle sekmesinde
  **Kaydet**'e basınca parçayla birlikte yazılır.

#### Tasarımlar

![Tasarımlar sekmesi](docs/images/designs_tr.png)

Kategori kütüphanesindeki semboller ve footprint'ler; hangilerinin hangi parçalar tarafından kullanıldığı.

#### Dosyadan Parça Ekle

![Dosyadan Parça Ekle sekmesi](docs/images/import_tr.png)

SnapEDA / Ultra Librarian vb. sitelerden indirilen dosyalardan (`.IntLib`, `.SchLib`, `.PcbLib`, `.zip`) parça ekler.
Sembol ve footprint ayrı dosyalar olarak tutulmaz; seçilen **kategorinin kütüphanesine birleştirilir** ve Excel'e
bir satır eklenir. Aynı sembol, footprint ya da parça başka bir kategoride zaten varsa uyarır.
Kaydetmeden önce sembol ve footprint adlarını değiştirebilirsin. **Temizle** dosya listesini ve sağdaki formun tamamını boşaltır.

#### İşlem Geçmişi

![İşlem Geçmişi sekmesi](docs/images/history_tr.png)

Yapılan tüm işlemler (ekleme, güncelleme, silme, 3D model, kategori, aktarım) ve **işlemi kimin yaptığı**; işleme, kategoriye ve kullanıcıya göre filtrelenebilir.
**↶ Bu işlemden önceki hale dön** ile işlem yedekten geri alınır.
**Geçmişi temizle…** ile geçmiş (istersen yedekler de) silinir.

Kullanıcı adı Windows oturumundan alınır; VMware Horizon gibi ortak sistemlerde herkes kendi hesabıyla görünür.
Görünen ad **Kullanıcı → Görünen adı değiştir…** ile değiştirilebilir; Windows hesabı ve bilgisayar adı her zaman ayrıca kaydedilir.

> Aynı Admin klasörünü birden fazla kişi kullanabilir ama kilitleme yoktur: iki kişi aynı parçayı aynı anda
> düzenlerse son kaydedenin değişikliği geçerli olur.

### Menüler

- **Kategori → Yeni Kategori…**: Yeni bir kategori için Excel, DbLib, SchLib ve PcbLib dosyalarını oluşturur.
- **Kategori → Kütüphane klasörünü aç**: Admin klasörünü Windows Gezgini'nde açar.
- **Kategori → Otomatik aktarım (admin → user)**: Otomatik aktarımı açar ya da kapatır.
- **Görünüm → Tema**: Altium (varsayılan), Açık, Koyu, Lacivert, Grafit, Gece Siyahı, Orman, Bej, Buz Mavisi.
- **Görünüm → Temaya uyan başlık çubuğu**: Kapalıyken Windows'un kendi başlık çubuğu kullanılır.
- **Görünüm → Dil / Language**: Türkçe / English.
- **Kullanıcı → Görünen adı değiştir…**: Geçmişe yazılacak ad.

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
4. Boş bir **User klasörü** seç (örn. `D:\Kutuphanem\Lib_User`; Admin'in içinde olamaz) ve **⇨ User klasörüne aktar**.
5. Altium'a User klasöründeki DbLib'leri ekle.

---

<a id="tr-sss"></a>

## Sık karşılaşılan durumlar

**Kutuda "Aktarım var … açık" yazıyor ya da "Şu dosyalar başka bir programda açık" uyarısı çıkıyor**
Altium (ya da Excel) User klasöründeki dosyaları kullanıyor. Altium'u kapat ya da kütüphaneleri Components panelinden kaldır;
otomatik aktarım kendiliğinden yapılır. Bu durumda hiçbir dosya değiştirilmemiştir.

**"Excel sürücüsü bulunamadı" uyarısı**
Microsoft Access Database Engine (64 bit) kurulu değil; [Gereksinimler](#tr-gereksinimler) bölümüne bak.

**Kütüphane klasörünü başka bir yere taşıdım**
Uygulamada Admin / User yollarını güncelle ve bir kez **⇨ User klasörüne aktar**'a bas. Sonra Altium'da
DbLib'leri yeni yerden yeniden ekle.

**3D model ekledim ama Altium'da görünmüyor**
İşlemin **İşlem Geçmişi** sekmesinde **3D Model** adıyla yer aldığını ve sağdaki kutuda **Son aktarım** yazdığını kontrol et.
Sonra Altium'da kütüphaneyi yenile. PCB'ye önceden yerleştirilmiş footprint'leri ayrıca kütüphaneden güncellemek gerekir.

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
