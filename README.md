# SWE307 – Project 5: ETL with Apache NiFi

MongoDB (EC2-1) ve MySQL (EC2-2) kaynaklarından veriyi NiFi ile toplayıp
HDFS'e JSON olarak yazan, Hive üzerinde analiz yapan bir ETL hattı.

## Mimari
MongoDB ──┐
          ├── NiFi ──► HDFS ◄── Hive ──► HiveQL analizleri
MySQL  ───┘

## Durum
- [x] Proje iskeleti
- [X] Veri hazırlığı
- [ ] EC2 + MongoDB / MySQL
- [ ] Hive kurulumu
- [ ] NiFi akışları
- [ ] Analitik sorgular