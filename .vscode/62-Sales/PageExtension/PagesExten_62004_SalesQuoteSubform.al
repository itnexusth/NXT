pageextension 62004 "NXT_Sales Quote Subform" extends "Sales Quote Subform"
{
    layout
    {
        addafter("Description 2")
        {
            field("Price description"; Rec."Price description")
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