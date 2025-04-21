pageextension 62009 "NXT_Sales Credit Memos" extends "Sales Credit Memos"
{
    layout
    {
        addafter("Sell-to Customer Name")
        {
            field("NXT_Ship-to Name"; Rec."Ship-to Name")
            {
                ApplicationArea = All;
            }
        }
        addafter(Amount)
        {
            field("Total VAT"; VATAmount)
            {
                ApplicationArea = All;
            }
        }
    }

    actions
    {
        // Add changes to page actions here
    }
    trigger OnAfterGetRecord()
    begin
        CalculateTotalVAT();
    end;

    local procedure CalculateTotalVAT()
    begin
        Rec.CalcFields("Amount Including VAT", Amount);
        VATAmount := Rec."Amount Including VAT" - Rec.Amount;

        if Rec."Prices Including VAT" and Rec.SalesLinesExist() then begin
            CalculateTotalSalesLineAndVATAmount(Rec, VATAmount2, TotalSalesLine);
            if (VATAmount <> VATAmount2) then begin
                VATAmount := VATAmount2;
            end;
        end;
    end;

    local procedure CalculateTotalSalesLineAndVATAmount(SalesHeader: Record "Sales Header"; var VATAmount: Decimal; var TempTotalSalesLine: Record "Sales Line" temporary)
    var
        TempSalesLine: Record "Sales Line" temporary;
        TempTotalSalesLineLCY: Record "Sales Line" temporary;
        SalesPost: Codeunit "Sales-Post";
        VATAmountText: Text[30];
        ProfitLCY: Decimal;
        ProfitPct: Decimal;
        TotalAdjCostLCY: Decimal;
    begin
        SalesPost.GetSalesLines(SalesHeader, TempSalesLine, 0);
        Clear(SalesPost);
        SalesPost.SumSalesLinesTemp(
          SalesHeader, TempSalesLine, 0, TempTotalSalesLine, TempTotalSalesLineLCY,
          VATAmount, VATAmountText, ProfitLCY, ProfitPct, TotalAdjCostLCY);
    end;


    var
        DocumentTotals: Codeunit "Document Totals";
        VATAmount: Decimal;
        VATAmount2: Decimal;
        TotalSalesLine: Record "Sales Line";
        InvoiceDiscountAmount: Decimal;
        InvoiceDiscountPct: Decimal;

}