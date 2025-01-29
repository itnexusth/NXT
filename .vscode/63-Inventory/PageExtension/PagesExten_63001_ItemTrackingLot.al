pageextension 63001 "NXT HH Transaction Line Lot" extends "BWK HH Transaction Line Lot"
{
    layout
    {
        // Add changes to page layout here
       //Customize BW.WW LEK Wannarat 19-12-2024 
        modify("BWK Serial No.")
        {
            Visible = false;
        }
       //Customize BW.WW LEK Wannarat 19-12-2024 
    }

    actions
    {
        // Add changes to page actions here
    }

    var
        myInt: Integer;
}