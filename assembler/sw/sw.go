package sw

var instrCode string = ""

func Str2Machine(in string) (string, error) {
	err := validate()
	if err != nil {
		return "", err
	}

}

func validate() error {
	return nil
}
