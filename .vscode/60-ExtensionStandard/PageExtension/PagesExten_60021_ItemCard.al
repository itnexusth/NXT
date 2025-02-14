pageextension 60021 "NXT Item Card" extends "Item Card"
{
    layout
    {
        // Add changes to page layout here
        addafter("BWK By Product")
        {
            field("NXT Yield % Item Card"; Rec."NXT Yield % Item Card")
            {
                ApplicationArea = All;
            }
            field("NXT Spec"; Rec."NXT Spec")
            {
                ApplicationArea = All;
            }
            field("NXT Setting Yield(%)"; Rec."NXT Setting Yield(%)")
            {
                ApplicationArea = All;
            }
        }

        addafter("Prevent Nagative Inventory")
        {
            field("NXT Assembly Order Type"; Rec."NXT Assembly Order Type")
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