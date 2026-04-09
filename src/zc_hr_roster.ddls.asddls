@EndUserText.label: 'Roster Header Projection'
@AccessControl.authorizationCheck: #NOT_REQUIRED
@Metadata.allowExtensions: true
define root view entity ZC_HR_ROSTER
  as projection on ZI_HR_ROSTER
{
  key RosterId,
  Department,
  StartDate,
  EndDate,
  CreatedBy,
  
  /* Associations */
  _RosterItems : redirected to composition child ZC_HR_ROSTER_ITM
}
