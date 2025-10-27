<?php

namespace App\Http\Controllers;

use App\Models\File;
use Exception;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Validator;

class FileApiController extends Controller
{
   public function index(){
        $data = [
            [
                'url_file' => "bots.jpg",
                'nama_ori' => 'bots.jpg',
                'mime' => 'image/jpg',
                'extensi' => 'jpg'
            ],
            [
                'url_file' => asset('file/gos.mp4'),
                'nama_ori' => 'gos.mp4',
                'mime' => 'video/mp4',
                'extensi' => 'mp4'
            ],
            [
                'url_file' => asset('file/cyber.mp3'),
                'nama_ori' => 'cyber.mp3',
                'mime' => 'audio/mpeg',
                'extensi' => 'mp3'
            ],
            [
                'url_file' => asset('file/makalah.pdf'),
                'nama_ori' => 'makalah.pdf',
                'mime' => 'text/pdf',
                'extensi' => 'pdf'
            ],
            [
                'url_file' => asset('file/makalah.docx'),
                'nama_ori' => 'makalah.docx',
                'mime' => 'text/docx',
                'extensi' => 'docx'
            ],
            [
                'url_file' => asset('file/my.txt'),
                'nama_ori' => 'my.txt',
                'mime' => 'text/txt',
                'extensi' => 'txt'
            ],
        ];

        return response()->json(['message' => "Berhasil menampilkan file", 'success' => true, 'data' => $data]);
   }

   public function create(Request $request){
        $validator = Validator::make($request->all(),[
            'files' => 'required|file'
        ]);

        if($validator->fails()){
            return response()->json(['message' => $validator->errors()->all(), 'success' => false]);
        }

        if($request->hasFile('files')){
            $file = $request->file('files');
            $nmfile = time() . '_' . $file->getClientOriginalName();
            $orifile = $file->getClientOriginalName();
            $mimefile = $file->getMimeType();
            $extfile = $file->getClientOriginalExtension();
            $file->move(public_path('upload'),$nmfile);
        }

        $data = File::create([
            'nama_file' => $nmfile,
            'nama_ori' => $orifile,
            'mime' => $mimefile,
            'extensi' => $extfile,
        ]);

        return response()->json(['message' => "Berhasil Mengupload file", 'success' => true, 'data' => $data]);
   }

   public function createList(Request $request){
        $validator = Validator::make($request->all(),[
            'files' => 'required',
            'files.*' => 'required|file'
        ]);

        if($validator->fails()){
            return response()->json(['message' => $validator->errors()->all(), 'success' => false]);
        }

        try{
            foreach($request->file('files') as $file){
                $nmfile = time() . '_' . $file->getClientOriginalName();
                $orifile = $file->getClientOriginalName();
                $mimefile = $file->getMimeType();
                $extfile = $file->getClientOriginalExtension();

                $file->move(public_path('upload'), $nmfile);
                
                File::create([
                    'nama_file' => $nmfile,
                    'nama_ori' => $orifile,
                    'mime' => $mimefile,
                    'extensi' => $extfile
                ]);
            }

            return response()->json(['message' => "Berhasil menambahkan file List", 'success' => true]);
        }catch(Exception $e){
            return response()->json(['message' => $e->getMessage(), 'success' => false]);
        }
   }
}
