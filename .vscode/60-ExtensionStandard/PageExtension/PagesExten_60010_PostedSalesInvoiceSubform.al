pageextension 60010 "NXT Posted Sales Inv. Subform" extends "Posted Sales Invoice Subform"
{
    layout
    {
        // Customize...Edit By TP as 30-10-2024 ASB2410-0488
        addbefore(Type)
        {
            field("NXT Select to Report"; Rec."NXT Select to Report")
            {
                ApplicationArea = All;
            }
        }

        addafter("No.")
        {
            field("NXT Transfer Order"; Rec."NXT Transfer Order")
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