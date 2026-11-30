# clm-terraform

BigFix CLM blueprint'indeki **Execute terraform file** nesnesiyle çalıştırılan Terraform klasörleri. Her klasör bir katalog olur.

| Klasör | Ne kurar |
|---|---|
| `gcp-network-storage` | VPC, subnet, firewall kuralı, Cloud Storage bucket: bölge, subnet aralığı ve bucket sınıfı formdan seçilir |
| `gcp-vm` | Compute Engine VM: işletim sistemi, vCPU, RAM, disk tipi/boyutu, zone ve public IP formdan seçilir |
| `gcp-vpc-nat` | Özel ağ: VPC, subnet, iç trafik kuralı; bölge, subnet aralığı, Cloud NAT ve IAP SSH seçilir |
| `gcp-bucket` | Cloud Storage bucket: konum, depolama sınıfı, sürümleme ve otomatik silme seçilir |
| `gcp-cloudsql` | Cloud SQL (PostgreSQL/MySQL) + veritabanı + `appuser`; şifre Secret Manager'a yazılır |
| `gcp-gke` | GKE Standard küme (zonal): düğüm sayısı, makine tipi, disk ve sürüm kanalı seçilir |
| `gcp-redis` | Memorystore Redis: bölge, katman, bellek ve sürüm seçilir |
| `gcp-pubsub` | Pub/Sub topic + subscription: saklama, onay süresi ve sıralama seçilir |
| `gcp-artifact-registry` | Artifact Registry deposu: bölge ve paket formatı seçilir |
| `gcp-dns` | Cloud DNS bölgesi: alan adı ve özel/genel görünürlük seçilir |

Yeni klasörler `clm.tf` (CLM değişkenleri ve sağlayıcı) ile `feature.tf`'i (sağlayıcı sürümü) `gcp-vm`'den aynen kopyalar; formda çıkacak değişkenler yalnızca `variables.tf`'e yazılır. Test projesinde Cloud SQL Admin, GKE, Redis ve Cloud DNS API'leri açık olmalı.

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
