pageextension 60017 "NXT Sales Vat Subpage" extends "BWK Sales Vat Subpage"
{
    layout
    {
        addafter("BWK Customer No.")
        {
            field("NXT Ship to"; Rec."NXT Ship to")
            {
                ApplicationArea = All;
                Caption = 'SHIP TO';
            }
        }
    }

    actions
    {
        modify("BWK Generate Vat Entry")
        {
            trigger OnAfterAction()
            var
                lBWKTaxReportLine: Record "BWK Tax Report Line";
                lSalesInvoiceHeader: Record "Sales Invoice Header";
                lSalesCrMemoHeader: Record "Sales Cr.Memo Header";
            begin
                lBWKTaxReportLine.Reset();
                lBWKTaxReportLine.SetFilter("BWK Tax Type", '%1', Rec."BWK Tax Type");
                lBWKTaxReportLine.SetFilter("BWK Document No.", '%1', Rec."BWK Document No.");
                if lBWKTaxReportLine.FindFirst() then begin
                    repeat
                        if lSalesCrMemoHeader.Get(lBWKTaxReportLine."BWK Tax Invoice No.") then begin
                            lBWKTaxReportLine."NXT Ship to address" := lSalesCrMemoHeader."Ship-to Address";
                        end;

                        if lSalesInvoiceHeader.Get(lBWKTaxReportLine."BWK Tax Invoice No.") then begin
                            lBWKTaxReportLine."NXT Ship to address" := lSalesInvoiceHeader."Ship-to Address";
                        end;

                        if lBWKTaxReportLine."NXT Ship to address" <> '' then begin
                            lBWKTaxReportLine.Modify();
                        end;
                    until lBWKTaxReportLine.Next() = 0;
                end;
            end;
        }
    }

    var
        myInt: Integer;
}