pageextension 60039 "NXT Sales Order Subform" extends "Sales Order Subform"
{
    layout
    {
        // Add changes to page layout here
        //Customize BW.WW LEK Wannarat 19-12-2024 
        addafter("Description 2")
        {
            field("Price description"; Rec."Price description")
            {
                ApplicationArea = All;
            }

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