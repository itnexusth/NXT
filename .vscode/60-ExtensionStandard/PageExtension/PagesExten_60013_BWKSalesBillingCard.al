pageextension 60013 "NXT Sales Billing Card" extends "BWK Sales Billing Card"
{
    layout
    {
        addafter("BWK Remaining Amount (LCY)")
        {
            field("NXT Billing Completely"; Rec."NXT Billing Completely")
            {
                ApplicationArea = All;
                trigger OnValidate()
                var
                    lBillingreceiptline: Record "BWK Billing & Receipt Line";
                    lCusledgerentry: Record "Cust. Ledger Entry";
                begin
                    lBillingreceiptline.Reset();
                    lBillingreceiptline.SetFilter("BWK Document Type", '%1', Rec."BWK Document Type");
                    lBillingreceiptline.SetFilter("BWK Document No.", '%1', Rec."BWK No.");
                    if lBillingreceiptline.FindFirst() then begin
                        repeat
                            lBillingreceiptline."NXT Billing Completely" := Rec."NXT Billing Completely";
                            lBillingreceiptline.Modify();

                            lCusledgerentry.Reset();
                            lCusledgerentry.SetFilter("Document No.", '%1', lBillingreceiptline."BWK Source Document No.");
                            if lCusledgerentry.FindFirst() then begin
                                lCusledgerentry."NXT Billing Completely" := Rec."NXT Billing Completely";
                                lCusledgerentry.Modify();
                            end;

                        until lBillingreceiptline.Next() = 0;
                    end;
                    CurrPage.Update();
                end;
            }
        }
    }

    actions
    {
        modify("BWK Get Posted Document")
        {
            trigger OnAfterAction()
            var
                lBillingreceiptline: Record "BWK Billing & Receipt Line";
                lCusledgerentry: Record "Cust. Ledger Entry";
            begin
                lBillingreceiptline.Reset();
                lBillingreceiptline.SetFilter("BWK Document Type", '%1', Rec."BWK Document Type");
                lBillingreceiptline.SetFilter("BWK Document No.", '%1', Rec."BWK No.");
                if lBillingreceiptline.FindFirst() then begin
                    repeat
                        lBillingreceiptline."NXT Billing Completely" := Rec."NXT Billing Completely";
                        lBillingreceiptline.Modify();

                        lCusledgerentry.Reset();
                        lCusledgerentry.SetFilter("Document No.", '%1', lBillingreceiptline."BWK Source Document No.");
                        if lCusledgerentry.FindFirst() then begin
                            lCusledgerentry."NXT Billing Completely" := Rec."NXT Billing Completely";
                            lCusledgerentry.Modify();
                        end;

                    until lBillingreceiptline.Next() = 0;
                end;
            end;
        }
        addafter("BWK Sales Billing")
        {
            action("NXT Sales Billing")
            {
                ApplicationArea = All;
                Caption = 'NXT Sales Billing';
                Promoted = true;
                PromotedCategory = Report;
                Image = PrintReport;

                trigger OnAction()
                var
                    BillingReceiptHeader: Record "BWK Billing & Receipt Header";
                begin
                    BillingReceiptHeader.reset;
                    BillingReceiptHeader.SetRange("BWK Document Type", Rec."BWK Document Type");
                    BillingReceiptHeader.SetRange("BWK No.", Rec."BWK No.");
                    REPORT.RunModal(REPORT::"NXT Sales Billing", true, true, BillingReceiptHeader);
                end;
            }
        }
    }

    var
        myInt: Integer;
}