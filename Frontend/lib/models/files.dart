class Files{
  final String urlFile;
  final String namaOriginal;
  final String mime;
  final String extensi;

  Files({required this.urlFile, required this.namaOriginal, required this.mime, required this.extensi});
  factory Files.fromJson(Map<String, dynamic> json){
    return Files(
      urlFile: json['url_file'],
      namaOriginal: json['nama_ori'],
      mime: json['mime'],
      extensi: json['extensi']
    );
  }
}