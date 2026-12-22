# Draw a seven-pixel italic wordmark with a shadow, using two pixels per cell.
# Each glyph is a sequence of seven rows encoded as seven-bit integers.
BEGIN {
    glyph["A"]="62 127 99 99 127 99 99"
    glyph["B"]="126 127 99 126 99 127 126"
    glyph["C"]="63 127 96 96 96 127 63"
    glyph["D"]="124 126 99 99 99 126 124"
    glyph["E"]="127 127 96 126 96 127 127"
    glyph["F"]="127 127 96 126 96 96 96"
    glyph["G"]="63 127 96 111 99 127 62"
    glyph["H"]="99 99 99 127 99 99 99"
    glyph["I"]="127 127 28 28 28 127 127"
    glyph["J"]="31 31 3 3 99 127 62"
    glyph["K"]="99 102 108 120 124 110 103"
    glyph["L"]="96 96 96 96 96 127 127"
    glyph["M"]="99 119 127 107 99 99 99"
    glyph["N"]="99 115 123 127 111 103 99"
    glyph["O"]="62 127 99 99 99 127 62"
    glyph["P"]="126 127 99 127 126 96 96"
    glyph["Q"]="62 127 99 99 107 126 59"
    glyph["R"]="126 127 99 127 124 110 103"
    glyph["S"]="63 127 96 62 3 127 126"
    glyph["T"]="127 127 28 28 28 28 28"
    glyph["U"]="99 99 99 99 99 127 62"
    glyph["V"]="99 99 99 99 54 62 28"
    glyph["W"]="99 99 99 107 127 119 99"
    glyph["X"]="99 119 54 28 54 119 99"
    glyph["Y"]="99 99 119 62 28 28 28"
    glyph["Z"]="127 127 6 28 48 127 127"

    # Fit at most five letters beside the sunset, even on a 103-column grid.
    label=toupper(label)
    gsub(/[^A-Z]/, "", label)
    if (!length(label)) label="GLOW"
    label=substr(label,1,5)
    for (i=1; i<=length(label); i++) {
        split(glyph[substr(label,i,1)], bits, " ")
        for (y=0; y<7; y++) {
            color=sprintf("255;%d;%d",int(228-115*y/6+0.5),157-2*y)
            for (x=0; x<7; x++) {
                if (int(bits[y+1]/(2^(6-x)))%2) {
                    col=9*(i-1)+x+int((7-y)/3)
                    pixel[y+1,col]="138;72;141"
                    pixel[y,col]=color
                }
            }
        }
    }
    for (y=0; y<8; y+=2) {
        last=""
        for (x=0; x<46; x++) {
            top=pixel[y,x] ? pixel[y,x] : "16;16;32"
            bottom=pixel[y+1,x] ? pixel[y+1,x] : "16;16;32"
            pair=top ";48;2;" bottom
            if (pair!=last) printf "\033[38;2;%sm", pair
            printf "▀"
            last=pair
        }
        printf "\033[0m\n"
    }
}
