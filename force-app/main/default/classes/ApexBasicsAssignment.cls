/**
 * @description     Apex Basic Assignment
 * @author          Dhruv Jain
 */
public class ApexBasicsAssignment {

    /**
     * @description Palindrome Check
     * @author  Dhruv Jain
     * @return Boolean For checking String is Palindrome or not
     * @param str String Input
     */

    public static Boolean isPalindrome(String str){
        Boolean ans = true;
        Integer i = 0;
        Integer j = str.length()-1;
        while(i<j){
            if(str.charAt(i) != str.charAt(j)){
                ans = false;
            }
            i++; j--;
        }
        System.debug(ans);
        return ans;
    }

    /**
     * @description Sum Of Digits
     * @author  Dhruv Jain
     * @return Integer For Sum Of Digits
     * @param num Integer Input
     */
    public static Integer sumOfDigits(Integer num){
        String n = ''+num;
        Integer sum = 0;
        for(Integer i = 0; i<n.length(); i++){
            sum += Integer.valueOf(n.substring(i,i+1));
        }
        System.debug(sum);
        return sum;
    }

    /**
     * @description Reversing of List
     * @author  Dhruv Jain
     * @return List<Integer> For storing Reversed List
     * @param inputList List<Integer> Input List
     */
    public static List<Integer> reverseList(List<Integer> inputList){
        List<Integer> reversedList = new List<Integer>();
        for(Integer i = inputList.size()-1; i>=0; i--){
            reversedList.add(inputList.get(i));
        }
        System.debug(reversedList);
        return reversedList;
    }

    /**
     * @description 2d to Map
     * @author  Dhruv Jain
     * @return Map<Integer, List<Integer>> For storing Map
     * @param inputList List<List<Integer>> Input List
     */
    public static Map<Integer, List<Integer>> map2DList(List<List<Integer>> inputList){
        Map<Integer, List<Integer>> myMap = new Map<Integer, List<Integer>>();
        Integer row = 0;
        for(List<Integer> lists : inputList){
            Set<Integer> sets = new Set<Integer>(lists);
            myMap.put(row, new List<Integer>(sets));
            row++;
        }
        System.debug(myMap);
        return myMap;
    }
    
    //Intermediate

    /**
     * @description For removing Duplicates from  String and then Sorting
     * @author  Dhruv Jain
     * @return List<List<String>> For storing Result List
     * @param inputList List<List<String>> Input List
     */
    public static List<List<String>> removeDuplicatesAndSort(List<List<String>> inputList){
        List<List<String>> ans = new List<List<String>>();
        
        
        for(List<String> lists : inputList){
            List<String> individual = new List<String>();
            for(String str : lists){
                Set<String> sets = new Set<String>();
                for(Integer i = 0; i<str.length(); i++){
                    String subChar = str.substring(i,i+1);
                    if(subChar != ';'){
                        sets.add(subChar);
                    }
                }
                List<String> forSort = new List<String>(sets);
                forSort.sort();
                String s = '';
                for(Integer i = 0; i<forSort.size(); i++){
                    s += forSort.get(i);
                    if(i != forSort.size()-1){
                         s+=';';
                    }
                }
                individual.add(s);
                s = '';
            }
            ans.add(new List<String>(individual));
        }
        System.debug(ans);
        return ans;
    }
    
    /**
     * @description For Clockwise rotaion of List
     * @author  Dhruv Jain
     * @return List<Integer> For storing Resultant List
     * @param inputList List<Integer> Input List
     * @param positions Integer Input
     */
    public static List<Integer> rotateClockwise(List<Integer> inputList, Integer positions){
        Integer n = inputList.size();
        Integer m = 0;
        positions = (n != 0) ? MATH.mod(positions,n) :0;
        List<Integer> res = new Integer[n];
        //Last Elements Coming in Front
        for(Integer i = n-positions; i < n; i++){
            res[m] = inputList[i];
            m++;
        }
        
        //Front Elements Coming in Last
        for(Integer i = 0 ; i < n-positions; i++){
            res[m] = inputList[i];
            m++;
        }
        System.debug(res);
        return res;
    }
    
    /**
     * @description For Anti-Clockwise rotaion of List
     * @author  Dhruv Jain
     * @return List<Integer> For storing Resultant List
     * @param inputList List<Integer> Input List
     * @param positions Integer Input
     */
    public static List<Integer> rotateAntiClockwise(List<Integer> inputList, Integer positions){
        Integer n = inputList.size();
        Integer m = 0;
        positions = (n != 0) ? MATH.mod(positions,n) :0;
        List<Integer> res = new Integer[n];
        //Last Elements Coming in Front
        for(Integer i = positions; i < n; i++){
            res[m] = inputList[i];
            m++;
        }
        
        //Front Elements Coming in Last
        for(Integer i = 0 ; i < positions; i++){
            res[m] = inputList[i];
            m++;
        }
        System.debug(res);
        return res;
    }
    
    /**
     * @description For Finding Leaders of List
     * @author  Dhruv Jain
     * @return List<Integer> For storing Resultant List
     * @param inputList List<Integer> Input List
     */
    public static List<Integer> findLeaders(List<Integer> inputList){
        Integer n = inputList.size();
        Boolean leader = true;
        List<Integer> leaders = new List<Integer>();
        for(Integer i = 0; i<n-1; i++){
            for(Integer j = i+1; j<n; j++){
                if(inputList[j] > inputList[i]){
                    leader = false;
                    break;
                }
            }
            if(leader){ 
                leaders.add(inputList[i]);
            }
            leader = true;
        }
        if(n!=0){
            leaders.add(inputList.get(n-1));
        }
        System.debug(leaders);
        return leaders;
    }    
    
}