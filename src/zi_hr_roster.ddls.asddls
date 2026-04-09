@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Roster Root View'
define root view entity ZI_HR_ROSTER 
  as select from zhr_roster
  composition [0..*] of ZI_HR_ROSTER_ITM as _RosterItems
{
  key roster_id as RosterId,
  department as Department,
  start_date as StartDate,
  end_date as EndDate,
  created_by as CreatedBy,
  
  /* Associations */
  _RosterItems
}
