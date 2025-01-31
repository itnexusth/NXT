pageextension 60040 "NXT_WHT Certificate List" extends "BWK WHT Certificate List"
{
    layout
    {
        addafter("BWK VAT Branch Code")
        {
            field("BWK WHT Base"; Rec."BWK WHT Base")
            {
                ApplicationArea = All;
            }
            field("BWK WHT Amount"; Rec."BWK WHT Amount")
            {
                ApplicationArea = All;
            }
        }
    }

    actions
    {
        // Add changes to page actions here
    }

    var
        myInt: Integer;
}