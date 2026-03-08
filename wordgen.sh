#!/bin/bash

# Wordgen - Advanced Wordlist Generator
# Created by janvsec
# Version 1.0

PURPLE="\e[38;5;141m"
BLUE="\e[38;5;75m"
GREEN="\e[38;5;82m"
GRAY="\e[38;5;245m"
RED="\e[38;5;196m"
YELLOW="\e[38;5;226m"
RESET="\e[0m"


VERSION="2.0"
SCRIPT_NAME="Wordgen"


declare -a COMMON_SUFFIXES=(
    "123" "1234" "12345" "123456" "1234567"
    "1" "12" "123" "007" "69" "420"
    "2020" "2021" "2022" "2023" "2024" "2025"
    "01" "02" "03" "04" "05" "06" "07" "08" "09" "10" "11" "12"
    "99" "00" "000" "0000"
    "!" "!!" "!!!" "?" "??" "???" "!?" "?!"
    "@" "#" "$" "%" "&" "*"
    "admin" "root" "user" "pass" "password"
)

declare -a COMMON_PREFIXES=(
    "my" "the" "mr" "ms" "dr" "prof"
    "ilove" "love" "iam" "im" "thisis"
    "new" "old" "big" "small" "super"
)

declare -a SPECIAL_CHARS=("_" "-" "." "," "+" "=" "@" "#" "$" "%" "^" "&" "*" "!" "?")

declare -a LEET_MAP=(
    's/[:alpha:]/&/g'  
)


leet_sub() {
    local word="$1"
    word=$(echo "$word" | sed \
        -e 's/a/[aA4@]/g' \
        -e 's/b/[bB8]/g' \
        -e 's/e/[eE3]/g' \
        -e 's/g/[gG9]/g' \
        -e 's/i/[iI1!]/g' \
        -e 's/l/[lL1!]/g' \
        -e 's/o/[oO0]/g' \
        -e 's/s/[sS5\$]/g' \
        -e 's/t/[tT7]/g' \
        -e 's/z/[zZ2]/g')
    echo "$word"
}


normalize() {
    echo "$1" | tr '[:upper:]' '[:lower:]' | tr -d ' '
}


capitalize() {
    echo "$1" | sed 's/^./\U&/'
}


uppercase() {
    echo "$1" | tr '[:lower:]' '[:upper:]'
}


toggle_case() {
    echo "$1" | sed 's/^./\L&/'
}


clean_input() {
    local input="$1"
    
    input=$(echo "$input" | tr -d '[:cntrl:]' | sed 's/^[[:space:]]*//;s/[[:space:]]*$//')
    echo "$input"
}


validate_input() {
    local prompt="$1"
    local default="$2"
    local input=""
    
    while true; do
        read -p "$prompt" input
        input=$(clean_input "$input")
        
        if [ -n "$input" ]; then
            echo "$input"
            return 0
        elif [ -n "$default" ]; then
            echo "$default"
            return 0
        else
            echo -e "${RED}Input cannot be empty. Please try again.${RESET}" >&2
        fi
    done
}


clear


echo -e "${PURPLE}"
echo "========================================="
echo "        ${SCRIPT_NAME} v${VERSION}"
echo "         Created by janvsec"
echo "========================================="
echo -e "${RESET}"


while true; do
    echo -e "${BLUE}Select target type${RESET}"
    echo -e "${GRAY}[1] Person"
    echo -e "[2] Company"
    echo -e "[3] Other"
    echo -e "[4] Exit${RESET}"
    echo ""
    
    read -p "Choice > " type
    type=$(clean_input "$type")
    
    case "$type" in
        1|2|3) break ;;
        4) echo -e "${YELLOW}Exiting...${RESET}"; exit 0 ;;
        *) echo -e "${RED}Invalid choice. Please select 1-4.${RESET}\n" ;;
    esac
done


declare -a base_words=()
declare -a processed_words=()
declare -A generated_words


echo ""
if [ "$type" = "1" ]; then
    echo -e "${PURPLE}Person Profile (Press Enter to skip optional fields)${RESET}"
    echo -e "${GRAY}(At least one field required)${RESET}"
    
    
    while true; do
        read -p "First name        > " firstname
        firstname=$(clean_input "$firstname")
        [ -n "$firstname" ] && base_words+=("$firstname") && break
        
        read -p "Last name         > " lastname
        lastname=$(clean_input "$lastname")
        [ -n "$lastname" ] && base_words+=("$lastname") && break
        
        echo -e "${RED}At least one field is required.${RESET}"
    done
    
    
    [ -z "$lastname" ] && read -p "Last name         > " lastname && lastname=$(clean_input "$lastname") && [ -n "$lastname" ] && base_words+=("$lastname")
    read -p "Nickname          > " nickname && nickname=$(clean_input "$nickname") && [ -n "$nickname" ] && base_words+=("$nickname")
    read -p "Birth year (YYYY) > " year && year=$(clean_input "$year") && [ -n "$year" ] && base_words+=("$year")
    read -p "Birth month       > " month && month=$(clean_input "$month") && [ -n "$month" ] && base_words+=("$month")
    read -p "Birth day         > " day && day=$(clean_input "$day") && [ -n "$day" ] && base_words+=("$day")
    read -p "Partner name      > " partner && partner=$(clean_input "$partner") && [ -n "$partner" ] && base_words+=("$partner")
    read -p "Child name        > " child && child=$(clean_input "$child") && [ -n "$child" ] && base_words+=("$child")
    read -p "Pet name          > " pet && pet=$(clean_input "$pet") && [ -n "$pet" ] && base_words+=("$pet")
    read -p "City              > " city && city=$(clean_input "$city") && [ -n "$city" ] && base_words+=("$city")
    read -p "Favorite hobby    > " hobby && hobby=$(clean_input "$hobby") && [ -n "$hobby" ] && base_words+=("$hobby")

elif [ "$type" = "2" ]; then
    echo -e "${PURPLE}Company Profile (Press Enter to skip optional fields)${RESET}"
    echo -e "${GRAY}(At least one field required)${RESET}"
    
    while true; do
        read -p "Company name      > " company
        company=$(clean_input "$company")
        [ -n "$company" ] && base_words+=("$company") && break
        echo -e "${RED}Company name is required.${RESET}"
    done
    
    read -p "Industry          > " industry && industry=$(clean_input "$industry") && [ -n "$industry" ] && base_words+=("$industry")
    read -p "Main product      > " product && product=$(clean_input "$product") && [ -n "$product" ] && base_words+=("$product")
    read -p "Founded year      > " year && year=$(clean_input "$year") && [ -n "$year" ] && base_words+=("$year")
    read -p "City              > " city && city=$(clean_input "$city") && [ -n "$city" ] && base_words+=("$city")
    read -p "Country           > " country && country=$(clean_input "$country") && [ -n "$country" ] && base_words+=("$country")

else
    echo -e "${PURPLE}Custom Keywords${RESET}"
    echo -e "${GRAY}(Enter at least 1 keyword)${RESET}"
    
    for i in {1..5}; do
        read -p "Keyword #${i}        > " kw
        kw=$(clean_input "$kw")
        [ -n "$kw" ] && base_words+=("$kw")
    done
    
    if [ ${#base_words[@]} -eq 0 ]; then
        echo -e "${RED}No keywords entered. Exiting.${RESET}"
        exit 1
    fi
fi


base_words=($(printf "%s\n" "${base_words[@]}" | sort -u))


echo ""
echo -e "${BLUE}Wordlist size${RESET}"
echo -e "${GRAY}[1] Small    (100-200 words)"
echo -e "[2] Medium   (500-1000 words)"
echo -e "[3] Large    (2000-5000 words)"
echo -e "[4] Custom   (specify number)"
echo -e "[5] Maximum  (all combinations)${RESET}"
echo ""

while true; do
    read -p "Choice > " size_choice
    size_choice=$(clean_input "$size_choice")
    
    case "$size_choice" in
        1) target=150; break ;;
        2) target=750; break ;;
        3) target=3500; break ;;
        4) 
            read -p "Enter target size > " target
            target=$(clean_input "$target")
            if [[ "$target" =~ ^[0-9]+$ ]] && [ "$target" -gt 0 ]; then
                break
            else
                echo -e "${RED}Please enter a valid positive number.${RESET}"
            fi
            ;;
        5) target=0; break ;;
        *) echo -e "${RED}Invalid choice. Please select 1-5.${RESET}" ;;
    esac
done


add_word() {
    local word="$1"
    if [ -n "$word" ] && [ ${#word} -le 50 ]; then  
        generated_words["$word"]=1
    fi
}


echo -e "\n${BLUE}Generating word variations...${RESET}"


for word in "${base_words[@]}"; do
    
    add_word "$word"
    add_word "$(capitalize "$word")"
    add_word "$(uppercase "$word")"
    add_word "$(toggle_case "$word")"
    
    
    add_word "${word}1"
    add_word "${word}12"
    add_word "${word}123"
    
    
    if [ ${#word} -gt 3 ]; then
        add_word "$(echo "$word" | rev)"
    fi
    
    
    add_word "$(leet_sub "$word")"
done


for word in "${base_words[@]}"; do
    for suffix in "${COMMON_SUFFIXES[@]}"; do
        add_word "${word}${suffix}"
        add_word "$(capitalize "${word}")${suffix}"
        add_word "${word}${suffix}${suffix}"
    done
done


for word in "${base_words[@]}"; do
    for prefix in "${COMMON_PREFIXES[@]}"; do
        add_word "${prefix}${word}"
        add_word "${prefix}$(capitalize "${word}")"
    done
done


if [ ${#base_words[@]} -gt 1 ]; then
    for ((i=0; i<${#base_words[@]}; i++)); do
        for ((j=0; j<${#base_words[@]}; j++)); do
            if [ $i -ne $j ]; then
                word1="${base_words[$i]}"
                word2="${base_words[$j]}"
                
                
                add_word "${word1}${word2}"
                add_word "$(capitalize "${word1}")${word2}"
                add_word "${word1}$(capitalize "${word2}")"
                
                
                for char in "${SPECIAL_CHARS[@]}"; do
                    add_word "${word1}${char}${word2}"
                done
            fi
        done
    done
fi


current_year=$(date +%Y)
years=($current_year $((current_year-1)) $((current_year-2)) $((current_year-3)) $((current_year-4)) "2020" "2019" "2018" "2000" "1990" "1980" "1970")

for word in "${base_words[@]}"; do
    for year in "${years[@]}"; do
        add_word "${word}${year}"
        add_word "${year}${word}"
        add_word "$(capitalize "${word}")${year}"
    done
done


for word in "${base_words[@]}"; do
    
    for num in "007" "69" "420" "123" "000" "111" "777"; do
        add_word "${word}${num}"
        add_word "${num}${word}"
    done
    
    
    for char in "${SPECIAL_CHARS[@]}"; do
        add_word "${word}${char}"
        add_word "${char}${word}"
    done
done


if [ "$target" -eq 0 ]; then
    echo -e "${YELLOW}Maximum mode: Generating all possible combinations...${RESET}"
    
    
    if [ ${#base_words[@]} -ge 3 ]; then
        for ((i=0; i<${#base_words[@]}; i++)); do
            for ((j=0; j<${#base_words[@]}; j++)); do
                for ((k=0; k<${#base_words[@]}; k++)); do
                    if [ $i -ne $j ] && [ $i -ne $k ] && [ $j -ne $k ]; then
                        add_word "${base_words[$i]}${base_words[$j]}${base_words[$k]}"
                    fi
                done
            done
        done
    fi
    
    
    for word in "${base_words[@]}"; do
        
        leeted=$(leet_sub "$word")
        add_word "$leeted"
        for suffix in "!" "@" "#" "$"; do
            add_word "${leeted}${suffix}"
        done
    done
fi


echo ""
while true; do
    read -p "Output filename (without .txt) > " filename
    filename=$(clean_input "$filename")
    if [ -n "$filename" ]; then
        break
    else
        echo -e "${RED}Filename cannot be empty.${RESET}"
    fi
done


output_file="${filename}.txt"


if [ "$target" -eq 0 ]; then
    
    printf "%s\n" "${!generated_words[@]}" | sort -u | sort -n > "$output_file"
else
    
    printf "%s\n" "${!generated_words[@]}" | sort -u | shuf | head -n "$target" | sort -n > "$output_file"
fi


final_count=$(wc -l < "$output_file")


echo ""
echo -e "${GREEN}=========================================${RESET}"
echo -e "${GREEN}Wordlist generation complete!${RESET}"
echo -e "${GREEN}=========================================${RESET}"
echo -e "${BLUE}Output file: ${YELLOW}${output_file}${RESET}"
echo -e "${BLUE}Total words: ${YELLOW}${final_count}${RESET}"
echo -e "${BLUE}Base keywords: ${YELLOW}${#base_words[@]}${RESET}"
echo -e "${BLUE}File size: ${YELLOW}$(du -h "$output_file" | cut -f1)${RESET}"


echo ""
echo -e "${PURPLE}Sample words (first 10):${RESET}"
head -n 10 "$output_file" | while read line; do
    echo -e "  ${GRAY}•${RESET} $line"
done

echo ""
echo -e "${GREEN}Thank you for using ${SCRIPT_NAME} v${VERSION} by janvsec${RESET}"
