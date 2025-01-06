pageextension 60032 "NXT Purchase Order Subform" extends "Purchase Order Subform"
{
    layout
    {
        // Add changes to page layout here
        addafter("Direct Unit Cost")
        {
            field("NXT Line Amount"; Rec."NXT Line Amount")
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