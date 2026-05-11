-- Consulta reporte Events - Eddy
select
    eve.id as event_id,
    eve.createddate as date_created,
    eve.lastmodifieddate as DateModified,
    eve.startdate as DateCompleted,
    en1.altname as AttendeeName,
    ate.response as AttendeeStatus,
    --eve.company as company_id,
    ent.entitytitle as company,
    --eve.contact as contact_id,
    con.entitytitle as contact,
    --eve.message,
    eve.status,
    eve.title,
    emp.entityid as organizer
from calendarevent eve
left join attendee ate
    on ate.calendarevent = eve.id
left join entity en1
    on en1.id = ate.attendee
left join entity ent
    on ent.id = eve.company
left join contact con
    on con.id = eve.contact
left join employee emp
    on emp.id = eve.organizer
where
    eve.startdate >= TO_DATE('$${Sfecha_inicio}$$T05:00:00', 'YYYY-MM-DD"T"HH24:MI:SS')
AND eve.startdate < TO_DATE('$${Sfecha_fin}$$T05:00:00', 'YYYY-MM-DD"T"HH24:MI:SS');
