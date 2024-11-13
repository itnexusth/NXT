pageextension 60006 "NXT Sales Invoice" extends "Sales Invoice"
{
    layout
    {
        moveafter("External Document No."; "Location Code") // Customize...Edit By TP as 24-10-2024 ASB2410-0386

        // Customize...Edit By TP as 05-11-2024 ASB2411-0062
        modify("Location Code")
        {
            trigger OnAfterValidate()
            var
                lLocation: Record Location;
            begin
                lLocation.Get(Rec."Location Code");
                if lLocation."NXT Consignment" then begin
                    Rec.TestField(Rec."Sell-to Customer No.", lLocation."NXT Sell-to Customer No.");
                end;
            end;
        }
        // Customize...Edit By TP as 05-11-2024 ASB2411-0062
    }

    actions
    {
        // Add changes to page actions here
    }

    var
        myInt: Integer;
}