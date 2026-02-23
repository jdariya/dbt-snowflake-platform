select 
    * 
from 
{{ ref('kept_visits_master_data') }} 
where territory != 'Pediatrics'