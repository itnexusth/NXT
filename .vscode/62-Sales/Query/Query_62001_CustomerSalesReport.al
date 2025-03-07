query 62001 "NXT Customer Sales Report"
{
    QueryType = Normal;

    elements
    {
        dataitem(Sales_Invoice_Header; "Sales Invoice Header")
        {
            DataItemTableFilter = "Sell-to Customer No." = filter(<> '');
            column(Sell_to_Customer_No_; "Sell-to Customer No.") { }
            column(Amount; Amount) { Method = Sum; }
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