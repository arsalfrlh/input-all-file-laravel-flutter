<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class File extends Model
{
    protected $table = "file";
    protected $fillable = ['nama_file','nama_ori','mime','extensi'];
}
