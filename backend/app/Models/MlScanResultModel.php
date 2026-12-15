<?php

namespace App\Models;

use CodeIgniter\Model;

class MlScanResultModel extends Model
{
    protected $table            = 'ml_scan_results';
    protected $primaryKey       = 'id';
    protected $useAutoIncrement = true;
    protected $returnType       = 'array';
    protected $useTimestamps    = false;

    protected $allowedFields = [
        'user_id',
        'product_id',
        'feature_type',
        'summary',
        'confidence',
        'tags',
        'raw_result',
        'processed_result',
        'accepted',
        'corrected_category_id',
        'created_at',
    ];
}
