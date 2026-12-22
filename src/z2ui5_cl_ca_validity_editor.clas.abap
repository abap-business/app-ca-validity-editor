CLASS z2ui5_cl_ca_validity_editor DEFINITION PUBLIC FINAL CREATE PUBLIC.
  PUBLIC SECTION.
    INTERFACES z2ui5_if_app.
    TYPES: BEGIN OF ty_row,
             a TYPE string,
             b TYPE string,
             c TYPE string,
             d TYPE string,
           END OF ty_row.
    DATA mt_result TYPE STANDARD TABLE OF ty_row WITH EMPTY KEY.
    DATA mv_status TYPE string.
    DATA mv_type TYPE string.
    DATA mv_first TYPE string.
    DATA mv_last TYPE string.
    DATA mv_label TYPE string.
    DATA mv_rows TYPE string.

  PROTECTED SECTION.
    DATA client TYPE REF TO z2ui5_if_client.
    METHODS example.
    METHODS refresh.
    METHODS view_display.
ENDCLASS.

CLASS z2ui5_cl_ca_validity_editor IMPLEMENTATION.
  METHOD z2ui5_if_app~main.
    me->client = client.
    IF client->check_on_init( ) OR client->get_event( ) = `EXAMPLE`.
      example( ).
    ELSEIF client->get_event( ) <> `RUN`.
      RETURN.
    ENDIF.
    refresh( ).
    view_display( ).
  ENDMETHOD.

  METHOD example.
    mv_first = |20260701|.
    mv_last = |20260731|.
    mv_label = |Promotion|.
    mv_rows = |20260101;20260831;Regular\n20261001;20261231;Winter|.
  ENDMETHOD.

  METHOD refresh.
    CLEAR mt_result.
    mv_type = `Error`.
    TRY.
        IF strlen( mv_first ) <> 8 OR strlen( mv_last ) <> 8 OR mv_first CN '0123456789' OR mv_last CN '0123456789'.
          mv_status = `Enter the override dates as YYYYMMDD.`.
          RETURN.
        ENDIF.
        DATA periods TYPE zcl_bus_ca_validity=>ty_periods.
        DATA row TYPE zcl_bus_ca_validity=>ty_period.
        DATA parts TYPE string_table.
        SPLIT mv_rows AT |\n| INTO TABLE DATA(rows).
        LOOP AT rows INTO DATA(line) WHERE table_line IS NOT INITIAL.
          SPLIT line AT `;` INTO TABLE parts.
          IF lines( parts ) <> 3 OR strlen( parts[ 1 ] ) <> 8 OR strlen( parts[ 2 ] ) <> 8
              OR parts[ 1 ] CN '0123456789' OR parts[ 2 ] CN '0123456789'.
            mv_status = `Expected YYYYMMDD;YYYYMMDD;value.`.
            RETURN.
          ENDIF.
          row-first = parts[ 1 ].
          row-last = parts[ 2 ].
          row-label = parts[ 3 ].
          APPEND row TO periods.
        ENDLOOP.
        DATA(result) = zcl_bus_ca_validity=>overlay( existing = periods
          replacement = VALUE #( first = mv_first last = mv_last label = mv_label ) ).
        mv_status = |Periods: { lines( result-periods ) } / gaps: { lines( result-gaps ) }|.
        LOOP AT result-periods INTO row.
          APPEND VALUE #( a = |{ row-first DATE = ISO }| b = |{ row-last DATE = ISO }| c = row-label ) TO mt_result.
        ENDLOOP.
        LOOP AT result-gaps INTO row.
          APPEND VALUE #( a = |{ row-first DATE = ISO }| b = |{ row-last DATE = ISO }| c = `(gap)` ) TO mt_result.
        ENDLOOP.
        SORT mt_result BY a.
        IF result-error IS NOT INITIAL.
          mv_status = result-error.
          CLEAR mt_result.
          RETURN.
        ENDIF.
        mv_type = `Success`.
      CATCH cx_root INTO DATA(error).
        CLEAR mt_result.
        mv_status = error->get_text( ).
    ENDTRY.
  ENDMETHOD.

  METHOD view_display.
    DATA view TYPE REF TO z2ui5_cl_ui5_view_builder.
    DATA page TYPE REF TO z2ui5_cl_ui5_view_builder.
    DATA node TYPE REF TO z2ui5_cl_ui5_view_builder.
    DATA bar TYPE REF TO z2ui5_cl_ui5_view_builder.
    DATA body TYPE REF TO z2ui5_cl_ui5_view_builder.
    DATA grid TYPE REF TO z2ui5_cl_ui5_view_builder.
    DATA left TYPE REF TO z2ui5_cl_ui5_view_builder.
    DATA right TYPE REF TO z2ui5_cl_ui5_view_builder.
    DATA list TYPE REF TO z2ui5_cl_ui5_view_builder.
    DATA cell TYPE REF TO z2ui5_cl_ui5_view_builder.

    view = z2ui5_cl_ui5_view_builder=>factory( )->ele( n = `View` ns = `mvc`
        )->a( n = `xmlns` v = `sap.m`
        )->a( n = `xmlns:mvc` v = `sap.ui.core.mvc`
        )->a( n = `xmlns:l` v = `sap.ui.layout`
        )->a( n = `displayBlock` v = `true`
        )->a( n = `height` v = `100%` ).
    page = view->ele( `Page`
        )->a( n = `title` v = `Validity Editor`
        )->a( n = `showNavButton` b = client->check_app_prev_stack( )
        )->a( n = `navButtonPress` v = client->_event_nav_app_leave( ) ).
    node = page->ele( `subHeader` ).
    bar = node->ele( `OverflowToolbar` ).
    bar->tag( `Button`
        )->a( n = `text` v = `Example`
        )->a( n = `press` v = client->_event( `EXAMPLE` )
        )->a( n = `icon` v = `sap-icon://education` ).
    bar->tag( `ToolbarSpacer` ).
    bar->tag( `Button`
        )->a( n = `text` v = `Apply override`
        )->a( n = `press` v = client->_event( `RUN` )
        )->a( n = `icon` v = `sap-icon://refresh`
        )->a( n = `type` v = `Emphasized` ).
    body = page->ele( `VBox`
        )->a( n = `class` v = `sapUiResponsiveContentPadding` ).
    body->tag( `Text`
        )->a( n = `text` v = `Interactive example · No SAP connection · Changes stay in this session`
        )->a( n = `class` v = `sapUiSmallMarginBottom` ).
    body->tag( `MessageStrip`
        )->a( n = `text` v = client->_bind( mv_status )
        )->a( n = `type` v = client->_bind( mv_type )
        )->a( n = `showIcon` v = `true`
        )->a( n = `class` v = `sapUiSmallMarginBottom` ).
    grid = body->ele( n = `Grid` ns = `l`
        )->a( n = `defaultSpan` v = `XL6 L6 M12 S12`
        )->a( n = `hSpacing` v = `1`
        )->a( n = `vSpacing` v = `1`
        )->a( n = `containerQuery` v = `true` ).
    left = grid->ele( `Panel`
        )->a( n = `headerText` v = `Inputs` ).
    right = grid->ele( `Panel`
        )->a( n = `headerText` v = `Proposed periods` ).
    left->tag( `Text` )->a( n = `text` v = `Use YYYYMMDD dates. Enter one existing period per line as start;end;value. The override wins on both boundary dates.` ).
    left->tag( `Label`
        )->a( n = `text` v = `Override from`
        )->a( n = `class` v = `sapUiSmallMarginTop` ).
    left->tag( `Input`
        )->a( n = `value` v = client->_bind( mv_first )
        )->a( n = `width` v = `100%`
        )->a( n = `maxLength` v = `80` ).
    left->tag( `Label`
        )->a( n = `text` v = `Override through`
        )->a( n = `class` v = `sapUiSmallMarginTop` ).
    left->tag( `Input`
        )->a( n = `value` v = client->_bind( mv_last )
        )->a( n = `width` v = `100%`
        )->a( n = `maxLength` v = `80` ).
    left->tag( `Label`
        )->a( n = `text` v = `Override value`
        )->a( n = `class` v = `sapUiSmallMarginTop` ).
    left->tag( `Input`
        )->a( n = `value` v = client->_bind( mv_label )
        )->a( n = `width` v = `100%`
        )->a( n = `maxLength` v = `80` ).
    left->tag( `Label`
        )->a( n = `text` v = `Existing periods`
        )->a( n = `class` v = `sapUiSmallMarginTop` ).
    left->tag( `TextArea`
        )->a( n = `value` v = client->_bind( mv_rows )
        )->a( n = `width` v = `100%`
        )->a( n = `rows` v = `7`
        )->a( n = `maxLength` v = `10000` ).
    list = right->ele( `Table`
        )->a( n = `items` v = client->_bind( mt_result )
        )->a( n = `growing` v = `true`
        )->a( n = `noDataText` v = `No results` ).
    node = list->ele( `columns` ).
    cell = node->ele( `Column` ).
    cell->tag( `Text` )->a( n = `text` v = `From` ).
    cell = node->ele( `Column`
        )->a( n = `minScreenWidth` v = `Tablet`
        )->a( n = `demandPopin` v = `true` ).
    cell->tag( `Text` )->a( n = `text` v = `Through` ).
    cell = node->ele( `Column`
        )->a( n = `minScreenWidth` v = `Tablet`
        )->a( n = `demandPopin` v = `true` ).
    cell->tag( `Text` )->a( n = `text` v = `Value` ).
    node = list->ele( `items` ).
    cell = node->ele( `ColumnListItem` ).
    node = cell->ele( `cells` ).
    node->tag( `Text` )->a( n = `text` v = `{A}` ).
    node->tag( `Text` )->a( n = `text` v = `{B}` ).
    node->tag( `Text` )->a( n = `text` v = `{C}` ).
    client->view_display( view->stringify( ) ).
  ENDMETHOD.
ENDCLASS.
