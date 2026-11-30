# clm-terraform

BigFix CLM blueprint'indeki **Execute terraform file** nesnesiyle çalıştırılan Terraform klasörleri. Her klasör bir katalog olur.

| Klasör | Ne kurar |
|---|---|
| `gcp-network-storage` | VPC, subnet, firewall kuralı, Cloud Storage bucket: bölge, subnet aralığı ve bucket sınıfı formdan seçilir |
| `gcp-vm` | Compute Engine VM: işletim sistemi, vCPU, RAM, disk tipi/boyutu, zone ve public IP formdan seçilir |

- Repoya şifre, anahtar ya da kimlik dosyası konmaz.
- Kaynak adlarına rastgele bir ek gelir, aynı katalog tekrar tekrar istenebilir.

## Klasörden katalog üretmek

`tools/New-ClmCatalog.ps1`, bir klasörün `variables.tf` dosyasından CLM'nin **Publish → Services → Import Service** ekranına yüklenecek ZIP'i üretir:

- `contains([...], var.x)` doğrulaması olan değişken formda açılır liste olur, diğerleri metin kutusu.
- Terraform'daki varsayılan değer formun varsayılanı olur.
- Etiket, `description`'ın `:` öncesindeki kısmıdır.

Kalıp olarak CLM'den dışa aktarılmış, çalışan bir Git-Terraform kataloğunun ZIP'i gerekir (Export Service Catalog). Bu ZIP organizasyon bilgisi içerdiği için repoya konmaz.

```powershell
.\tools\New-ClmCatalog.ps1 -Folder gcp-network-storage -ServiceName "GCP Network Storage Plus" -TemplateZip <kalip.zip> -OutDir <cikti-klasoru>
```

İçe aktarmada: Cloud Template ve Approval **Map Only**; Catalog, Form, Workflow ve Service Catalog ilk seferde **New**, güncellemede **Map & Overwrite**.
