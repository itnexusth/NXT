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
        addafter("BWK AR Voucher")
        {
            action("NXT AR Voucher")
            {
                ApplicationArea = All;
                Caption = 'NXT AR Voucher';
                Promoted = true;
                PromotedCategory = Report;
                // PromotedIsBig = true;
                Image = PrintReport;

                trigger OnAction()
                var
                    NXTARVoucher: Report "NXT AR Voucher";
                    SalesHeader: Record "Sales Header";
                begin
                    SalesHeader.reset;
                    SalesHeader.Copy(Rec);
                    NXTARVoucher."BWK SetGLEntry"(SalesHeader);
                    NXTARVoucher.RunModal();
                end;
            }
            action("NXT Sales Invoice")
            {
                ApplicationArea = All;
                Caption = 'NXT Sales Invoice Preprint';
                Promoted = true;
                PromotedCategory = Report;
                // PromotedIsBig = true;
                Image = PrintReport;

                trigger OnAction()
                var
                    RecSalesHeader: Record "Sales Header";
                begin
                    RecSalesHeader.RESET;
                    RecSalesHeader.SetRange("Document Type", Rec."Document Type");
                    RecSalesHeader.SetRange("No.", Rec."No.");
                    Report.Run(Report::"NXT - Report Sales Invoice", TRUE, TRUE, RecSalesHeader);
                end;
            }
        }

    }

    var
        myInt: Integer;
}