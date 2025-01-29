query 62000 "NXT Item Sales Report"
{
    QueryType = Normal;

    elements
    {
        dataitem(Sales_Invoice_Line; "Sales Invoice Line")
        {
            DataItemTableFilter = Type = filter(item);
            column(No_; "No.") { }
            column(Line_Amount; "Line Amount") { Method = Sum; }
            filter(Posting_Date_Filter; "Posting Date") { }
            filter(ItemNo_Filter; "No.") { }
        }
    }

    var
        myInt: Integer;

    trigger OnBeforeOpen()
    begin

    end;
}