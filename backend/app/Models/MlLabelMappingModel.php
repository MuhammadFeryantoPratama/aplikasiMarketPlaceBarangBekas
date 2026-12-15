<?php

namespace App\Models;

use CodeIgniter\Model;

class MlLabelMappingModel extends Model
{
    protected $table            = 'ml_label_mappings';
    protected $primaryKey       = 'id';
    protected $useAutoIncrement = true;
    protected $returnType       = 'array';
    protected $useTimestamps    = false;

    protected $allowedFields = [
        'label',
        'category_id',
        'weight',
        'min_confidence',
        'created_at',
    ];
}
