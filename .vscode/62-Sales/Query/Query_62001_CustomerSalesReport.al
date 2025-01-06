query 62001 "NXT Customer Sales Report"
{
    QueryType = Normal;

    elements
    {
        dataitem(Sales_Invoice_Line; "Sales Invoice Line")
        {
            DataItemTableFilter = Type = filter(item);
            column(Sell_to_Customer_No_; "Sell-to Customer No.") { }
            column(Line_Amount; "Line Amount") { Method = Sum; }
            filter(Posting_Date_Filter; "Posting Date") { }
            filter(CustomerNo_Filter; "Sell-to Customer No.") { }
        }
    }

    var
        myInt: Integer;

    trigger OnBeforeOpen()
    begin

    end;
}