if [ -f admin_password.txt ]
then
    ADMIN_PASSWORD=$(<admin_password.txt)
else
    echo "Error: admin_password.txt file not found!"
    exit 1
fi

while true
do

    echo "===================================="
    echo "       LibManage Command Menu"
    echo "===================================="

    echo "1. Add Student"
    echo "2. Add Book"
    echo "3. Display All Students"
    echo "4. Display All Books"
    echo "5. Search a Book"
    echo "6. Show Book Details Using Book ID"
    echo "7. Count Students and Books"
    echo "8. Sort Books by Name"
    echo "9. Borrow Book"
    echo "10. Return Book"
    echo "0. Exit"

    echo "===================================="

    read -p "Enter your choice: " choice

    case $choice in

        1)
            read -s -p "Enter Admin Password: " password
            echo ""

            if [ "$password" = "$ADMIN_PASSWORD" ]
            then
                echo "Admin Access Granted!"
                echo "Enter Student Information"

                read -p "Student ID: " id
                read -p "Student Name: " name
                read -p "Department: " dept

                if [ -z "$id" ] || [ -z "$name" ] || [ -z "$dept" ]
                then
                    echo "Error: All fields are required!"
                elif grep -q "^$id|" students.txt 2>/dev/null
                then
                    echo "Error: Student ID already exists!"
                else
                    if [ -s students.txt ] && [ "$(tail -c 1 students.txt | wc -l)" -eq 0 ]
                    then
                        echo "" >> students.txt
                    fi

                    echo "$id|$name|$dept" | tee -a students.txt

                    echo "Student added successfully!"
                fi

            else
                echo "Access Denied! Wrong Admin Password."
            fi
            ;;

        2)
            read -s -p "Enter Admin Password: " password
            echo ""

            if [ "$password" = "$ADMIN_PASSWORD" ]
            then
                echo "Admin Access Granted!"
                echo "Enter Book Information"

                read -p "Book ID: " id
                read -p "Book Name: " name
                read -p "Author: " author
                read -p "Category: " category
                read -p "Total Copies: " copies

                if [ -z "$id" ] || [ -z "$name" ] || [ -z "$author" ] || [ -z "$category" ] || [ -z "$copies" ]
                then
                    echo "Error: All fields are required!"
                elif ! [[ "$copies" =~ ^[0-9]+$ ]] || [ "$copies" -le 0 ]
                then
                    echo "Error: Copies must be a positive number!"
                elif grep -q "^$id|" books.txt 2>/dev/null
                then
                    echo "Error: Book ID already exists!"
                else
                    if [ -s books.txt ] && [ "$(tail -c 1 books.txt | wc -l)" -eq 0 ]
                    then
                        echo "" >> books.txt
                    fi

                    echo "$id|$name|$author|$category|$copies" | tee -a books.txt

                    echo "Book added successfully!"
                fi

            else
                echo "Access Denied! Wrong Admin Password."
            fi
            ;;

        3)
            if [ -f students.txt ]
            then
                echo "===== All Students ====="
                cat students.txt
            else
                echo "Error: students.txt file not found!"
            fi
            ;;

        4)
            if [ -f books.txt ]
            then
                echo "===== All Books ====="
                cat books.txt
            else
                echo "Error: books.txt file not found!"
            fi
            ;;

        5)
            if [ -f books.txt ]
            then
                read -p "Enter book name: " book

                if grep -i -F -q "$book" books.txt
                then
                    echo "Book found successfully!"
                    grep -i -F "$book" books.txt
                else
                    echo "Error: Book not found!"
                fi
            else
                echo "Error: books.txt file not found!"
            fi
            ;;

        6)
            if [ -f books.txt ]
            then
                read -p "Enter Book ID: " id

                if awk -F'|' -v id="$id" '$1 == id {found=1} END {exit !found}' books.txt
                then
                    awk -F'|' -v id="$id" '
                    $1 == id {
                        print "Book ID: " $1
                        print "Book Name: " $2
                        print "Author: " $3
                        print "Category: " $4
                        print "Available Copies: " $5
                    }
                    ' books.txt
                else
                    echo "Error: Book ID not found!"
                fi
            else
                echo "Error: books.txt file not found!"
            fi
            ;;

        7)
            if [ -f students.txt ] && [ -f books.txt ]
            then
                echo "Total Students:"
                wc -l < students.txt

                echo "Total Book Records:"
                wc -l < books.txt
            else
                echo "Error: Required data file is missing!"
            fi
            ;;

        8)
            if [ -f books.txt ]
            then
                echo "===== Books Sorted by Name ====="
                sort -t'|' -k2 books.txt
            else
                echo "Error: books.txt file not found!"
            fi
            ;;

        9)
            if [ -f students.txt ] && [ -f books.txt ]
            then
                read -p "Enter Student ID: " sid
                read -p "Enter Book ID: " bid

                if grep -q "^$sid|" students.txt && grep -q "^$bid|" books.txt
                then
                    if grep -q "^$sid|$bid|" borrowed_books.txt 2>/dev/null
                    then
                        echo "Error: This student already borrowed this book!"

                    elif awk -F'|' -v id="$bid" '$1==id && $5>0 {found=1} END {exit !found}' books.txt
                    then
                        if [ ! -f borrowed_books.txt ]
                        then
                            touch borrowed_books.txt
                        fi

                        awk -F'|' -v id="$bid" '
                        BEGIN {OFS="|"}
                        $1==id {$5=$5-1}
                        {print}
                        ' books.txt > temp.txt

                        mv temp.txt books.txt

                        borrow_date=$(date +"%Y-%m-%d")
                        echo "$sid|$bid|$borrow_date" >> borrowed_books.txt

                        echo ""
                        echo "Book borrowed successfully!"
                        echo "===== Borrowed Book Information ====="

                        awk -F'|' -v id="$bid" '
                        $1==id {
                            print "Book ID: " $1
                            print "Book Name: " $2
                            print "Author: " $3
                            print "Category: " $4
                            print "Available Copies: " $5
                        }
                        ' books.txt

                        echo "Student ID: $sid"
                        echo "Borrow Date: $borrow_date"

                    else
                        echo "Error: Book is not available!"
                    fi
                else
                    echo "Error: Invalid Student ID or Book ID!"
                fi
            else
                echo "Error: Required data file is missing!"
            fi
            ;;

        10)
            if [ -f borrowed_books.txt ] && [ -f books.txt ]
            then
                read -p "Enter Student ID: " sid
                read -p "Enter Book ID: " bid

                if grep -q "^$sid|$bid|" borrowed_books.txt
                then
                    awk -F'|' -v s="$sid" -v b="$bid" '
                    BEGIN {OFS="|"}
                    !($1==s && $2==b) {print}
                    ' borrowed_books.txt > temp.txt

                    mv temp.txt borrowed_books.txt

                    awk -F'|' -v id="$bid" '
                    BEGIN {OFS="|"}
                    $1==id {$5=$5+1}
                    {print}
                    ' books.txt > temp.txt

                    mv temp.txt books.txt

                    return_date=$(date +"%Y-%m-%d")

                    echo ""
                    echo "Book returned successfully!"
                    echo "===== Returned Book Information ====="

                    awk -F'|' -v id="$bid" '
                    $1==id {
                        print "Book ID: " $1
                        print "Book Name: " $2
                        print "Author: " $3
                        print "Category: " $4
                        print "Available Copies: " $5
                    }
                    ' books.txt

                    echo "Student ID: $sid"
                    echo "Return Date: $return_date"

                else
                    echo "Error: No borrowed record found!"
                fi
            else
                echo "Error: Borrowed book record not found!"
            fi
            ;;

        0)
            echo "Thank you for using LibManage!"
            break
            ;;

        *)
            echo "Invalid choice! Please try again."
            ;;

    esac

    echo ""

done
