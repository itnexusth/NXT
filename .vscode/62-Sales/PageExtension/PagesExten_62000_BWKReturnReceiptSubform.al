pageextension 62000 "NXT Return Receipt Subform" extends "BWK Return Receipt Subform"
{
    layout
    {
        // Add changes to page layout here
        addafter(Description)
        {
            //Customize BW.WW LEK Wannarat 19-12-2024 ASB2412-0015
            field("NXT Return Case"; Rec."NXT Return Case")
            {
                ApplicationArea = All;
            }
            //Customize BW.WW LEK Wannarat 19-12-2024 ASB2412-0015
        }
    }

    actions
    {
        // Add changes to page actions here
    }

    var
        myInt: Integer;
}