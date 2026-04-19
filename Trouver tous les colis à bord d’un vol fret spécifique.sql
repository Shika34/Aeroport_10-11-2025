select * 
from colis_fret
join vol 
on colis_fret.id_vol = vol.id_vol 
where id_avion = '169'