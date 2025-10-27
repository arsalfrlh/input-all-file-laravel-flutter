import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';
import 'package:toko/models/files.dart';

class ApiService {
  final String baseUrl = "http://192.168.1.245:8000/api";

  Future<Map<String, dynamic>> addFile(File file)async{
    try{
      final request = http.MultipartRequest("POST", Uri.parse("$baseUrl/file/tambah"));
      request.files.add(await http.MultipartFile.fromPath("files", file.path));
      
      final response = await request.send();
      final responseData = await http.Response.fromStream(response);
      if(response.statusCode == 200){
        return json.decode(responseData.body);
      }else{
        return{
          "success": false,
          "message": json.decode(responseData.body)
        };
      }
    }catch(e){
      return{
        "success": false,
        "message": e
      };
    }
  }

  Future<Map<String, dynamic>> addFileList(List<File> file)async{
    try{
      final request = http.MultipartRequest("POST", Uri.parse("$baseUrl/file/tambah/list"));
      for(int i = 0; i < file.length; i++){
        request.files.add(await http.MultipartFile.fromPath("files[]", file[i].path));
      }

      final response = await request.send();
      final responseData = await http.Response.fromStream(response);
      if(response.statusCode == 200){
        return json.decode(responseData.body);
      }else{
        return{
          "success": false,
          "message": json.decode(responseData.body)
        };
      }
    }catch(e){
      return{
        "success": false,
        "message": e
      };
    }
  }

  Future<List<Files>> getAllFile()async{
    try{
      final response = await http.get(Uri.parse("$baseUrl/file"));
      if(response.statusCode == 200){
        final List<dynamic> data = json.decode(response.body)['data'];
        return data.map((item) => Files.fromJson(item)).toList();
      }else{
        throw Exception(json.decode(response.body));
      }
    }catch(e){
      throw Exception(e);
    }
  }

  Future<File> downloadFile(Files files)async{
    try{
      final response = await http.get(Uri.parse(files.urlFile));
      if(response.statusCode == 200){
        final directory = await getTemporaryDirectory();
        final file = File("${directory.path}${files.namaOriginal}");
        await file.writeAsBytes(response.bodyBytes);
        return file;
      }else{
        throw Exception(json.decode(response.body));
      }
    }catch(e){
      throw Exception(e);
    }
  }
}