select address, unit_no, bedrooms, bathrooms, rent, predicted_rent
from property, unit
where property.property_id = unit.property_id
and city = 'Tempe'
and status = 'available'
and rent <= predicted_rent;

select request_id, address, unit_no, name, description, ai_category, ai_urgency
from maintenance_request, property, person
where maintenance_request.property_id = property.property_id
and maintenance_request.tenant_id = person.person_id
and landlord_id = 4
and status <> 'resolved';

select property_id, avg(rating), count(*)
from review
group by property_id
having count(*) >= 4;

insert into maintenance_request
values (148, 74, 20, '102', 'Garbage disposal is jammed and makes a humming noise', 'open', '2026-11-07', null, null, 'appliance', 'medium');

select *
from maintenance_request
where request_id = 148;

update maintenance_request
set status = 'resolved', resolved_date = '2026-11-09', cost = 95.00
where request_id = 148;

select *
from maintenance_request
where request_id = 148;

select *
from review
where tenant_id = 115 and property_id = 7;

delete from review
where tenant_id = 115 and property_id = 7;

select *
from review
where tenant_id = 115 and property_id = 7;
