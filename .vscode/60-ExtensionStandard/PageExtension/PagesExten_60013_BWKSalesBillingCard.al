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
        modify(BWKRemark)//PT -- 17032025 -- WCB2503-0220
        {
            trigger OnAfterValidate()
            var
                BillingReceiptHeader: Record "BWK Billing & Receipt Header";
            begin
                Clear(WorkDescription);
                BillingReceiptHeader.Reset();
                BillingReceiptHeader.SetFilter("BWK Document Type", '%1', BillingReceiptHeader."BWK Document Type"::"Sales Billing");
                BillingReceiptHeader.SetFilter("BWK No.", '%1', Rec."BWK No.");
                BillingReceiptHeader.SetFilter("BWK Status", '%1', Rec."BWK Status"::Open);
                if BillingReceiptHeader.FindFirst() then begin
                    BillingReceiptHeader.Calcfields("BWK Remark");
                    If BillingReceiptHeader."BWK Remark".HasValue() then begin
                        BillingReceiptHeader."BWK Remark".CreateInStream(MyInStream, TextEncoding::UTF8);
                        MyInStream.Read(WorkDescription);
                    end;
                    Rec."NXT Remark" := WorkDescription;
                    Rec.Modify();
                end;
            end;
        }

        modify("BWK Bill/Pay-to Cust/Vend No.")
        {
            trigger OnAfterValidate()
            var
                ShipAddress: Record "Ship-to Address";
                Cust: Record Customer;
            begin
                if not Cust.Get(Rec."BWK Bill/Pay-to Cust/Vend No.") then
                    Cust.Init();

                ShipAddress.Reset();
                ShipAddress.SetRange("Customer No.", Rec."BWK Bill/Pay-to Cust/Vend No.");
                ShipAddress.SetRange(Code, Cust."Ship-to Code");
                if ShipAddress.FindFirst() then begin
                    Rec.SetBWKRemark(ShipAddress.Name);
                    CurrPage.Update();
                end;
            end;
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
        WorkDescription: Text;
        MyInStream: InStream;
}