# Movie Favorites

## Kurulum

1. 'moviefavorites.xcodeproj' dosyasini Xcode ile acin.
2. 'moviefavorites/moviefavorites/Resources/Secrets.xcconfig' icinde TMDB anahtarini girin:
   * 'TMDB_API_KEY = <YOUR_KEY>'
   
3. iOS Simulator ile build & run yapin.

## Mimari Ozet

* MVVM katmanlari ayridir (View / ViewModel / Model).
* Navigation Coordinator Pattern ile yonetilir.
* Veri katmani: Repository + Service (protocol tabanli).
* Asenkron islemler: Swift Concurrency (async/await).
* Dependency Injection: Protocol tabanli repository ve service katmani kullanilmistir.
* Persistence: Core Data (favori listeleri ve filmler).

## Ozellikler

* Film arama (TMDB API)
* Pagination (sonsuz scroll ile incremental veri yukleme)
* Arama gecmisi (son 10 arama, UserDefaults)
* Filtreleme (yil, puan, tur)
* Siralama (A-Z, Z-A, tarih, puan)
* Favori yonetimi:
  * Birden fazla favori listesi
  * Liste ekleme / silme / yeniden adlandirma
  * Filmleri listeler arasi tasima
  * Tum listelerden kaldirma
  
* Optimistic UI updates (favori islemlerinde anlik UI guncelleme)
* Image caching (NSCache ile)
* Light / Dark mode destegi
* Lokalizasyon (TR / EN)
* Basit authentication akisi (register / login / logout)

## Teknik Detaylar

* URLSession + Codable ile network katmani
* Core Data ile iliskisel veri modeli (List / Movie / ListItem)
* Combine ile favori durumunun senkronizasyonu
* SwiftUI State management (StateObject, Published)
* Task cancellation ile concurrency kontrolu

## Testler

Xcode Testing framework kullanilmistir.

Kapsanan senaryolar:

* MoviesViewModel
  * Bos arama kontrolu (empty search validation)
  
* FavoritesViewModel
  * Liste olusturma
  * Liste yukleme
  
### Ornek Test Ciktilari

Tum testler basariyla calismaktadir:

* MoviesViewModel shows error for empty search → Passed
* FavoritesViewModel creates list → Passed
* FavoritesViewModel loads lists → Passed

## Bilinen Noktalar / Gelistirme Onerileri

* Genre filter sabit ID listesi ile sinirli (Action/Comedy/Drama/Sci-Fi)
* Authentication production-level security (hashing vs.) icermemektedir
* UI test coverage artirilabilir
