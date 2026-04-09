@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Roster Item View'
define view entity ZI_HR_ROSTER_ITM 
  as select from zhr_roster_itm
  association to parent ZI_HR_ROSTER as _RosterHeader 
    on $projection.RosterId = _RosterHeader.RosterId
{
  key roster_id as RosterId,
  key emp_id as EmpId,
  key shift_date as ShiftDate,
  shift_type as ShiftType,
  status as Status,
  
  /* Associations */
  _RosterHeader
}
