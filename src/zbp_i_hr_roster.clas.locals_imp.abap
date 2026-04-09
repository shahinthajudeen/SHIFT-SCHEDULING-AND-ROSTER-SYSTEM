" --- 1. Global Memory Buffer Class ---
" (Strict Mode requires global data to be inside a class)
CLASS lcl_buffer DEFINITION.
  PUBLIC SECTION.
    CLASS-DATA: gt_roster_create TYPE TABLE OF zhr_roster,
                gt_roster_update TYPE TABLE OF zhr_roster,
                gt_roster_delete TYPE TABLE OF zhr_roster,

                gt_item_create   TYPE TABLE OF zhr_roster_itm,
                gt_item_update   TYPE TABLE OF zhr_roster_itm,
                gt_item_delete   TYPE TABLE OF zhr_roster_itm.
ENDCLASS.

" --- 2. Handler Class Definition ---
CLASS lhc_Roster DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.
    " Header Methods
    METHODS get_instance_authorizations FOR INSTANCE AUTHORIZATION
      IMPORTING keys REQUEST requested_authorizations FOR Roster RESULT result.
    METHODS create FOR MODIFY
      IMPORTING entities FOR CREATE Roster.
    METHODS update FOR MODIFY
      IMPORTING entities FOR UPDATE Roster.
    METHODS delete FOR MODIFY
      IMPORTING keys FOR DELETE Roster.
    METHODS read FOR READ
      IMPORTING keys FOR READ Roster RESULT result.
    METHODS lock FOR LOCK
      IMPORTING keys FOR LOCK Roster.

    " Association Method (Links Child to Header)
    METHODS cba_Rosteritems FOR MODIFY
      IMPORTING entities_cba FOR CREATE Roster\_RosterItems.

    " Item Methods
    METHODS update_item FOR MODIFY
      IMPORTING entities FOR UPDATE RosterItem.
    METHODS delete_item FOR MODIFY
      IMPORTING keys FOR DELETE RosterItem.
    METHODS read_item FOR READ
      IMPORTING keys FOR READ RosterItem RESULT result.
ENDCLASS.

" --- 3. Handler Class Implementation ---
CLASS lhc_Roster IMPLEMENTATION.
  METHOD get_instance_authorizations.
  ENDMETHOD.

  METHOD create.
    LOOP AT entities INTO DATA(ls_entity).
      APPEND VALUE #(
        roster_id  = ls_entity-RosterId
        department = ls_entity-Department
        start_date = ls_entity-StartDate
        end_date   = ls_entity-EndDate
        created_by = ls_entity-CreatedBy
      ) TO lcl_buffer=>gt_roster_create.
      APPEND VALUE #( %cid = ls_entity-%cid RosterId = ls_entity-RosterId ) TO mapped-roster.
    ENDLOOP.
  ENDMETHOD.

  METHOD update.
    LOOP AT entities INTO DATA(ls_entity).
      SELECT SINGLE * FROM zhr_roster WHERE roster_id = @ls_entity-RosterId INTO @DATA(ls_db).
      IF sy-subrc = 0.
        IF ls_entity-%control-Department = if_abap_behv=>mk-on. ls_db-department = ls_entity-Department. ENDIF.
        IF ls_entity-%control-StartDate = if_abap_behv=>mk-on. ls_db-start_date = ls_entity-StartDate. ENDIF.
        IF ls_entity-%control-EndDate = if_abap_behv=>mk-on. ls_db-end_date = ls_entity-EndDate. ENDIF.
        APPEND ls_db TO lcl_buffer=>gt_roster_update.
      ENDIF.
    ENDLOOP.
  ENDMETHOD.

  METHOD delete.
    LOOP AT keys INTO DATA(ls_key).
      APPEND VALUE #( roster_id = ls_key-RosterId ) TO lcl_buffer=>gt_roster_delete.
    ENDLOOP.
  ENDMETHOD.

  METHOD read.
    IF keys IS NOT INITIAL.
      SELECT * FROM zhr_roster FOR ALL ENTRIES IN @keys WHERE roster_id = @keys-RosterId INTO TABLE @DATA(lt_roster_db).
      LOOP AT lt_roster_db INTO DATA(ls_db).
        APPEND VALUE #( RosterId = ls_db-roster_id Department = ls_db-department StartDate = ls_db-start_date EndDate = ls_db-end_date CreatedBy = ls_db-created_by ) TO result.
      ENDLOOP.
    ENDIF.
  ENDMETHOD.

  METHOD lock.
  ENDMETHOD.

  METHOD cba_Rosteritems.
    LOOP AT entities_cba INTO DATA(ls_cba).
      LOOP AT ls_cba-%target INTO DATA(ls_target).
        APPEND VALUE #(
          roster_id  = ls_cba-RosterId
          emp_id     = ls_target-EmpId
          shift_date = ls_target-ShiftDate
          shift_type = ls_target-ShiftType
          status     = ls_target-Status
        ) TO lcl_buffer=>gt_item_create.

        APPEND VALUE #( %cid = ls_target-%cid RosterId = ls_cba-RosterId EmpId = ls_target-EmpId ShiftDate = ls_target-ShiftDate ) TO mapped-rosteritem.
      ENDLOOP.
    ENDLOOP.
  ENDMETHOD.

  METHOD update_item.
    LOOP AT entities INTO DATA(ls_entity).
      SELECT SINGLE * FROM zhr_roster_itm WHERE roster_id = @ls_entity-RosterId AND emp_id = @ls_entity-EmpId AND shift_date = @ls_entity-ShiftDate INTO @DATA(ls_db).
      IF sy-subrc = 0.
        IF ls_entity-%control-ShiftType = if_abap_behv=>mk-on. ls_db-shift_type = ls_entity-ShiftType. ENDIF.
        IF ls_entity-%control-Status = if_abap_behv=>mk-on. ls_db-status = ls_entity-Status. ENDIF.
        APPEND ls_db TO lcl_buffer=>gt_item_update.
      ENDIF.
    ENDLOOP.
  ENDMETHOD.

  METHOD delete_item.
    LOOP AT keys INTO DATA(ls_key).
      APPEND VALUE #( roster_id = ls_key-RosterId emp_id = ls_key-EmpId shift_date = ls_key-ShiftDate ) TO lcl_buffer=>gt_item_delete.
    ENDLOOP.
  ENDMETHOD.

  METHOD read_item.
    IF keys IS NOT INITIAL.
      SELECT * FROM zhr_roster_itm FOR ALL ENTRIES IN @keys WHERE roster_id = @keys-RosterId AND emp_id = @keys-EmpId AND shift_date = @keys-ShiftDate INTO TABLE @DATA(lt_item_db).
      LOOP AT lt_item_db INTO DATA(ls_db).
        APPEND VALUE #( RosterId = ls_db-roster_id EmpId = ls_db-emp_id ShiftDate = ls_db-shift_date ShiftType = ls_db-shift_type Status = ls_db-status ) TO result.
      ENDLOOP.
    ENDIF.
  ENDMETHOD.
ENDCLASS.

" --- 4. Save Sequence (Saver Class) ---
CLASS lsc_ZI_HR_ROSTER DEFINITION INHERITING FROM cl_abap_behavior_saver.
  PROTECTED SECTION.
    METHODS finalize REDEFINITION.
    METHODS check_before_save REDEFINITION.
    METHODS save REDEFINITION.
    METHODS cleanup REDEFINITION.
    METHODS cleanup_finalize REDEFINITION.
ENDCLASS.

CLASS lsc_ZI_HR_ROSTER IMPLEMENTATION.
  METHOD finalize.
  ENDMETHOD.

  METHOD check_before_save.
  ENDMETHOD.

  METHOD save.
    " Save Headers
    IF lcl_buffer=>gt_roster_create IS NOT INITIAL. INSERT zhr_roster FROM TABLE @lcl_buffer=>gt_roster_create. ENDIF.
    IF lcl_buffer=>gt_roster_update IS NOT INITIAL. UPDATE zhr_roster FROM TABLE @lcl_buffer=>gt_roster_update. ENDIF.
    IF lcl_buffer=>gt_roster_delete IS NOT INITIAL.
      LOOP AT lcl_buffer=>gt_roster_delete INTO DATA(ls_delete).
        DELETE FROM zhr_roster WHERE roster_id = @ls_delete-roster_id.
        DELETE FROM zhr_roster_itm WHERE roster_id = @ls_delete-roster_id.
      ENDLOOP.
    ENDIF.

    " Save Child Items
    IF lcl_buffer=>gt_item_create IS NOT INITIAL. INSERT zhr_roster_itm FROM TABLE @lcl_buffer=>gt_item_create. ENDIF.
    IF lcl_buffer=>gt_item_update IS NOT INITIAL. UPDATE zhr_roster_itm FROM TABLE @lcl_buffer=>gt_item_update. ENDIF.
    IF lcl_buffer=>gt_item_delete IS NOT INITIAL.
      LOOP AT lcl_buffer=>gt_item_delete INTO DATA(ls_item_del).
        DELETE FROM zhr_roster_itm WHERE roster_id = @ls_item_del-roster_id AND emp_id = @ls_item_del-emp_id AND shift_date = @ls_item_del-shift_date.
      ENDLOOP.
    ENDIF.
  ENDMETHOD.

  METHOD cleanup.
    CLEAR: lcl_buffer=>gt_roster_create, lcl_buffer=>gt_roster_update, lcl_buffer=>gt_roster_delete, lcl_buffer=>gt_item_create, lcl_buffer=>gt_item_update, lcl_buffer=>gt_item_delete.
  ENDMETHOD.

  METHOD cleanup_finalize.
    CLEAR: lcl_buffer=>gt_roster_create, lcl_buffer=>gt_roster_update, lcl_buffer=>gt_roster_delete, lcl_buffer=>gt_item_create, lcl_buffer=>gt_item_update, lcl_buffer=>gt_item_delete.
  ENDMETHOD.
ENDCLASS.
