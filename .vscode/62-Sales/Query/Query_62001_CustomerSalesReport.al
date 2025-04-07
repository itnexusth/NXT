query 62001 "NXT Customer Sales Report"
{
    QueryType = Normal;

    elements
    {
        dataitem(Value_Entry; "Value Entry")
        {
            DataItemTableFilter = "Item Ledger Entry Type" = filter('Sale'), "Expected Cost" = filter(false), "Source Type" = filter('Customer');
            column(Source_No_; "Source No.") { }
            column(Sales_Amount__Actual_; "Sales Amount (Actual)") { Method = Sum; }
            column(Cost_Amount__Actual_; "Cost Amount (Actual)") { Method = Sum; }
            column(Posting_Date; "Posting Date") { }
            filter(Posting_Date_Filter; "Posting Date") { }
            filter(SourceNo_Filter; "Source No.") { }
        }
    }

    var
        myInt: Integer;

    trigger OnBeforeOpen()
    begin

    end;
}