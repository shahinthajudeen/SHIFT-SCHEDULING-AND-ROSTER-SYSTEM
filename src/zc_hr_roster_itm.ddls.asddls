@EndUserText.label: 'Roster Item Projection'
@AccessControl.authorizationCheck: #NOT_REQUIRED
@Metadata.allowExtensions: true
define view entity ZC_HR_ROSTER_ITM
  as projection on ZI_HR_ROSTER_ITM
{
  key RosterId,
  key EmpId,
  key ShiftDate,
  ShiftType,
  Status,
  
  /* Associations */
  _RosterHeader : redirected to parent ZC_HR_ROSTER
}
