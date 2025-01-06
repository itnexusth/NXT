pageextension 60034 "NXT Units of Measure" extends "Units of Measure"
{
    layout
    {
        // Add changes to page layout here
        addafter("International Standard Code")
        {
            field("NXT Convert Pack"; Rec."NXT Convert Pack")
            {
                ApplicationArea = All;
            }
            field("NXT Convert KG"; Rec."NXT Convert KG")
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