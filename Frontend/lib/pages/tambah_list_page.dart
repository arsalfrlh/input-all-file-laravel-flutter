import 'dart:io';

import 'package:awesome_dialog/awesome_dialog.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:toko/pages/tambah_file_page.dart';
import 'package:toko/services/api_service.dart';

class TambahListPage extends StatefulWidget {
  const TambahListPage({super.key});

  @override
  State<TambahListPage> createState() => _TambahListPageState();
}

class _TambahListPageState extends State<TambahListPage> {
  final ApiService apiService = ApiService();
  List<File> fileList = [];

  void pilih(BuildContext context)async{
    final FilePickerResult? pickedFile = await FilePicker.platform.pickFiles(type: FileType.any, allowMultiple: true);
    if(pickedFile != null){
      // bisa seperti ini
      // for(int i = 0; i < pickedFile.paths.length; i++){
      //   fileList.add(
      //     File(pickedFile.paths[i]!)
      //   );
      // }
      setState(() {
        fileList = pickedFile.paths.map((item) => File(item!)).toList();
      });

      AwesomeDialog(
        context: context,
        dialogType: DialogType.success,
        animType: AnimType.bottomSlide,
        title: "Berhasil",
        desc: "File sudah terpilih ${fileList.toString()}",
        btnOkOnPress: (){}
      ).show();
    }
  }

  void _tambah(BuildContext context)async{
    if(fileList.isNotEmpty){
      showDialog(
        context: context, 
        builder: (context) => const Center(child: CircularProgressIndicator(),));

      final response = await apiService.addFileList(fileList);
      Navigator.of(context, rootNavigator: true).pop();

      if(response['success'] == true){
        if(response['success'] == true){
          AwesomeDialog(
            context: context,
            dialogType: DialogType.success,
            animType: AnimType.bottomSlide,
            title: "Sukses",
            desc: response['message'],
            btnOkOnPress: (){}
          ).show();
        }else{
          AwesomeDialog(
            context: context,
            dialogType: DialogType.error,
            animType: AnimType.bottomSlide,
            title: "Error",
            desc: response['message'].toString(),
            btnOkOnPress: (){},
            btnOkColor: Colors.red
          ).show();
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        centerTitle: false,
        elevation: 0,
        backgroundColor: const Color(0xFF00BF6D),
        foregroundColor: Colors.white,
        title: const Text("Tambah File List"),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 16.0),
        child: Column(
          children: [
            ProfilePic(
              imageUploadBtnPress: () => pilih(context),
            ),
            const Divider(),
            const SizedBox(height: 16.0),
            ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: fileList.length,
              itemBuilder: (context, index) {
                return Icon(Icons.upload_file, size: 80,);
              },
            ),
            const SizedBox(height: 16.0),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                SizedBox(
                  width: 120,
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.push(context, MaterialPageRoute(builder: (context) => TambahFilePage()));
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Theme.of(context)
                          .textTheme
                          .bodyLarge!
                          .color!
                          .withOpacity(0.08),
                      foregroundColor: Colors.white,
                      minimumSize: const Size(double.infinity, 48),
                      shape: const StadiumBorder(),
                    ),
                    child: const Text("Tambah File"),
                  ),
                ),
                const SizedBox(width: 16.0),
                SizedBox(
                  width: 160,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF00BF6D),
                      foregroundColor: Colors.white,
                      minimumSize: const Size(double.infinity, 48),
                      shape: const StadiumBorder(),
                    ),
                    onPressed: () => _tambah(context),
                    child: const Text("Save Update"),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class ProfilePic extends StatelessWidget {
  const ProfilePic({
    required this.imageUploadBtnPress,
  });

  final VoidCallback imageUploadBtnPress;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16.0),
      margin: const EdgeInsets.symmetric(vertical: 16.0),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(
          color:
              Theme.of(context).textTheme.bodyLarge!.color!.withOpacity(0.08),
        ),
      ),
      child: Stack(
        alignment: Alignment.bottomRight,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(50),
            child: Icon(Icons.upload, size: 120,),
          ),
          InkWell(
            onTap: imageUploadBtnPress,
            child: CircleAvatar(
              radius: 13,
              backgroundColor: Theme.of(context).primaryColor,
              child: const Icon(
                Icons.add,
                color: Colors.white,
                size: 20,
              ),
            ),
          )
        ],
      ),
    );
  }
}